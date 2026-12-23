---
title: "读 PgBouncer 1.26.2 的修复提交"
emoji: "🪪"
topics: ["postgresql", "pgbouncer", "セキュリティ", "oss", "考察"]
published_at: "2026-12-24"
---

12月15日发布的 PgBouncer 1.26.2，光漏洞修复就有10个。版本副标题是 "Ten for the price of one"。我读完变更日志和这10个修复提交，又把其中一个追溯到2012年引入它的那个提交：当 PgBouncer 设置为向数据库查询密码（`auth_query`）时，本应没有密码的用户，用 `md5` 这个字符串就能登录。

> `md5` 是作为"绝不会匹配的值"写进去的。就我读到的代码而言，**它在被引入的那个提交里就已经能匹配了**。到了2025年，另一个漏洞的修复又在使用默认 `auth_query` 的环境里，把过期用户全都送到了这个值上。随修复加入的测试只确认了过期用户的旧密码会被拒绝，于是通过了。我认为，拒绝应该写成分支，而不是写成一个值。

---

## 用大白话说

PgBouncer 是站在应用和数据库（PostgreSQL）之间的前台。它在名册里查来人的名字，口令对了就放行。名册可以不放在手边，而是设置成每次去问数据库。这次的事，发生在设置成"去问"的时候。

有些人的口令栏，问回来是空的：从来没设过口令的人；如果用标准的问法，还包括口令已经过期的人。为了拒绝他们，前台在那一栏写上"md5"三个字符，当作谁的口令都对不上的记号。可是负责核对的环节把它当成了普通口令。所以，只要知道这种人的名字，说一句"md5"就能通过前台。

12月15日的版本堵上了这个洞，同时还修了另外9个。如果你在用 PgBouncer，先别管细节，先升级到 1.26.2。这篇文章要追的是：本该对不上的记号为什么对上了，测试又为什么没发现。

## 关于这篇文章

我读的是这些：

- [PgBouncer 变更日志](https://www.pgbouncer.org/changelog.html)中 1.26.2 的部分（2026-12-15）
- [1.26.1 到 1.26.2 的差异](https://github.com/pgbouncer/pgbouncer/compare/pgbouncer_1_26_1...pgbouncer_1_26_2)里20个提交中，带 CVE（漏洞的统一编号）的10个
- 1.24.0、1.24.1、1.26.1 的相关代码，以及2012年的 [`35a8a576`](https://github.com/pgbouncer/pgbouncer/commit/35a8a5768c68da946689fb31bc6a0867e62edfc6)

我没有复现这些漏洞，没有编译 PgBouncer，也没有启动数据库。以下内容都来自阅读代码和文档。

## "不可能的值"其实是3个字符的明文

PgBouncer 可以把用户密码放在本地文件里，也可以去 PostgreSQL 取。取的时候用的查询就是 `auth_query`。当密码列返回 NULL（没有值）时，1.26.1 是这样写的：

```c
/*
 * NULL - set an md5 password with an impossible value,
 * so that nothing will ever match
 */
password = "md5";
length = 3;
```

PostgreSQL 保存的 MD5 密码长35个字符，`md5` 后面还有32个。不存在3个字符就结束的 MD5，所以什么都对不上。作者的思路看起来是这样。

负责核对的一方不这么读。1.26.1 的 `get_password_type()` 只有在字符串以 `md5` 开头、长度正好35、其余字符种类也符合时，才判定为 MD5。不符合的再看是不是 SCRAM（较新的保存格式），也不是就算明文。于是3个字符的 `md5` 成了明文密码"md5"。

修复提交 [`d297aaa8`](https://github.com/pgbouncer/pgbouncer/commit/d297aaa800) 说得很短：

> That assumption was wrong.
>
> （那个假设是错的。）

![小黑（sumi）把写着 md5 的钥匙形纸牌插进锁孔形状的门，门的另一边有几只手举着同样形状的牌子](/images/pgbouncer-1-26-2-null-md5/zh/01-key-shaped-tag.webp)

## 2012年就已经能匹配

我最初的猜测是，后来加上了明文或 SCRAM 的支持，才让原本成立的前提垮掉。这种故事很常见。打开引入它的提交，发现不是这样。

`35a8a576` 的编写日期是2012年1月18日。当时的判断是：

```c
#define isMD5(passwd) (memcmp(passwd, "md5", 3) == 0 \
		&& strlen(passwd) == MD5_PASSWD_LEN)
```

长度条件已经在了。核对函数在 `plain` 时，直接用 `strcmp` 比较保存值和输入；在 `md5` 时，把不满足 `isMD5` 的保存值当作明文，算出 MD5 再比较。不管走哪条路，保存值"md5"都会和输入"md5"匹配。

提交说明里写着：

> Tested with trust and md5 auth_types only.
>
> （只用 trust 和 md5 两种认证方式测试过。）

`md5` 方式是测过的，大概用的是有密码的用户。至于有没有人对 NULL 用户输入过"md5"，从这句话看不出来。

按变更日志，受影响的版本是 1.6.0 到 1.26.1。1.6 发布于2015年8月1日，所以这个问题随正式版流通了约11年4个月。从2012年写下代码算起会更长，但那三年半它还没进入正式版。

## 过期用户是被2025年的修复送过去的

这11年里，掉进这个洞的人并不一直是同一批。

1.24.0 默认的 `auth_query` 是 `SELECT usename, passwd FROM pg_shadow WHERE usename=$1`，不看过期时间那一列。返回 NULL 的，只有没设密码的用户。

不看过期时间，本身是另一个漏洞：密码过期了，照样能通过 PgBouncer。这就是 CVE-2025-2291。在2025年4月16日的 1.24.1 中，默认查询改成了：

```sql
SELECT rolname, CASE WHEN rolvaliduntil < now() THEN NULL ELSE rolpassword END
FROM pg_authid WHERE rolname=$1 AND rolcanlogin
```

过期就返回 NULL。作为 SQL，这么改是对的。只是 NULL 的去处正是那个 `md5`。1.24.1 的源码里，那3个字符还在。

也就是说，在使用默认查询的环境里，过期用户的待遇是这样变化的：

| 版本 | 用旧密码 | 用 `md5` |
| --- | --- | --- |
| 1.24.0 | 放行（CVE-2025-2291） | 拒绝 |
| 1.24.1–1.26.1 | 拒绝 | **放行**（CVE-2026-145678） |
| 1.26.2 | 拒绝 | 拒绝 |

这张表是我根据变更日志和源码拼出来的。1.24.0 右边那一格是我的读法：保存值是真正的密码，所以和 `md5` 对不上（密码本身就是"md5"的人除外）。如果停留在旧版本，只把配置里的 `auth_query` 换成新的写法，待遇就和中间那一行相同。

知道旧密码的，是本人和身边的人。而 `md5` 只要知道名字，谁都能输入。就过期用户而言，这次修复反而扩大了能进来的人的范围。

![小黑（sumi）扳动铁轨道岔，载着沙漏的小车沿 1.24.1 的新轨道驶向写着 md5 的敞开的门](/images/pgbouncer-1-26-2-null-md5/zh/02-switch-track.webp)

## 测试写了，也通过了

1.24.1 的 `test/test_auth.py` 里有一个过期测试：

```python
pg.sql("ALTER USER someuser VALID UNTIL '1999-01-01'")

with pytest.raises(
    psycopg.OperationalError, match="password authentication failed"
):
    bouncer.test(user="someuser", password="anypasswd")
```

`anypasswd` 是这个用户真正的密码。测试把期限设为1999年，确认真密码也会被拒绝。作为针对已报告漏洞的回归测试（防止同一问题再次出现的测试），这很正当。到 1.26.1 它仍是同样的形式。

不过，它确认的是"旧密码进不来"，不是"任何密码都进不来"。用值来表示拒绝时，这两件事并不相同。像这种会把保存值也当明文来读的代码，只要放一个固定值，就会有一个与它匹配的输入。

1.26.2 的测试则对没设密码和已过期的两种用户，都试了 `md5` 和 `anypasswd`。

## 只换成空字符串，会掉进隔壁的洞

1.26.2 的改法是把 `password = "md5"` 改成 `password = ""`。看上去只是用一个值换另一个值。它之所以够用，是因为前面还有一个提交：

> This commit depends on that previous commit: without it, an empty stored password would be accepted by SCRAM.
>
> （本提交依赖前一个提交：没有它，空的保存密码会被 SCRAM 接受。）

前一个提交 [`8b0b641b`](https://github.com/pgbouncer/pgbouncer/commit/8b0b641b06) 是10个中的另一个（CVE-2026-145680）。`plain` 和 `md5` 的核对里，有"保存值为空就拒绝"的分支。SCRAM 的入口没有。所以保存值为空的用户，用空密码就能进来。

如果只先合入换成空字符串的修改，在 `auth_type = scram-sha-256` 的环境里，口令不过是从"md5"变成了"空"。这两个漏洞编号不同，报告者也不同，但顺序不能弄错。

## 哪些和你的配置有关

我按触发条件重新排列了这10个漏洞，条件依据变更日志的描述。越靠上，我越想先查。没写版本的行，请看变更日志。

| 条件 | CVE（2026-） | 会发生什么 |
| --- | --- | --- |
| transaction / statement 连接池模式 | 145683 | 只要有一个有效登录，就能以其他用户的身份执行 SQL |
| 使用 `auth_query`（`plain` / `md5` / `scram-sha-256`） | 145678 | 上文说的用 `md5` 登录 |
| 使用 `auth_query`（`plain` / `trust` / `cert` / `peer`） | 145682 | 登录用户的 SQL 会以 `auth_user` 的权限执行 |
| `scram-sha-256`，且有保存密码为空的用户 | 145680 | 用空密码就能登录 |
| `auth_type = hba`，且对非复制连接设有 `ldap` 规则（1.25.0 起） | 145679 | 复制连接会套用错误的规则，未认证的客户端可以用 `auth_file` 里没有的用户登录 |
| `log_connections` 开启（默认，1.23.0 起） | 145687 | 尚未登录的一方可以触发对已释放内存的读取，也可能崩溃 |
| 明文密码认证，且有保存值为 SCRAM 格式的用户 | 145686 | 过长的密码会让整个进程停止响应；调高过 `max_packet_size` 时还可能崩溃 |
| 用 `KILL` 或重新加载配置移除数据库 | 145684 | 使用已释放的内存，也可能崩溃 |
| 开启了预处理语句支持（1.21.0 起） | 145681 | 内存不足时重复释放 |
| 连接的服务器怀有恶意 | 145685 | 最多45字节的缓冲区溢出 |

没有把 `md5` 放在第一位，是因为 145683 的条件更宽。为了复用连接而使用 PgBouncer 的人，很可能会选 transaction 模式（默认是 session）。客户端的大数据包还没发完，服务器连接就先被归还，剩下的字节会流进接下来使用那个位置的另一条连接。提交说明写着 "no timing race"，也就是不靠碰运气的时机。来历则是 "The condition dates back to the initial revision (2007)."，比 `md5` 还早。

变更日志说，默认的 session 模式不受 145683 影响。同一个提交也修改了客户端在数据包中途断开时的处理，包括 session 模式。这并不是说 session 模式下能发起同样的攻击。即便如此，还有别的漏洞会影响 session 环境，所以这不能当作不升级的理由。

![小黑（sumi）把一根粗管子从 A 箱转向 B 箱，还没送完的长纸条剩下的部分流进了 B 箱](/images/pgbouncer-1-26-2-null-md5/zh/03-half-parcel.webp)

## 我的看法

我从中带走的，不是 `md5` 这个值选得不好。在这样的核对逻辑下，换成别的固定值，也可能出现同样的洞。

"不会匹配的值"，需要核对一方的每一条路径都遵守这个约定，而那些路径都在写下这个值的地方之外。用 `md5` 时，核对函数不知道这个约定；用空字符串时，SCRAM 的入口不知道。约定只写在注释里。即使在同一个文件中，修改核对函数的人也未必会读到那条注释。

所以，"没有密码"最好作为状态，而不是作为值来保存。设一个"无密码"标志，在进入密码核对之前就分支拒绝。PgBouncer 的代码里，已经有一个用于"用户不存在"的标志 `mock_auth`，`check_client_passwd()` 首先就看它并拒绝。

但这个标志不能直接拿来用。在 1.26.1 中，`mock_auth` 也会拒绝证书认证这类不用密码的登录。没设密码、用证书登录的正当用户也会被挡在外面。需要的是和"没有这个用户"分开的"没有密码"状态。

1.26.2 的选择是放一个空字符串，由各个接收方分别拒绝空值。如果提交说明没错，NULL 的问题就此堵上了。只是以后若再多一条核对密码的路径，那里也得加一行拒绝空值的代码。这样改比新增状态的差异小，作为漏洞修复，我认为是合理的选择。至于这是不是当时的理由，提交里没有写。

另一点是关于测试。写拒绝的测试时，我们会放进"以前能通过的输入"。1.24.1 的测试就是这样。它只能说明那一个输入会被拒绝。拒绝的测试里，还应该加上**你自己用来表示拒绝的那个值**。哨兵值（被赋予特殊含义的值）是 `md5`，就输入 `md5`。只要多加一个用例，这个测试在2025年4月就应该失败了。

想在自己的代码里找，可以搜 `"!"`、`"x"`、`"*"`、`"invalid"`、`-1`、`"0000-00-00"` 这类赋值，旁边的注释写着"不可能的值"。找到之后，把那个值原样输入试试。

## 没有确认的事

- 实际登录。用 `md5` 通过 PgBouncer 之后，到 PostgreSQL 的连接如何建立，应该取决于配置，我没有查
- 说2012年的代码"能匹配"，是读核对函数得出的结论，没有运行当时的版本
- 这10个漏洞是否真的被利用过。在变更日志和提交里，我没有找到相关描述

10个中有8个，提交里写的报告者是 "Anthropic OSS program (@oss-scanner)"。`md5` 属于另外2个，由 Wangda Tan (@wangdatan) 报告。

## 出处

- [PgBouncer changelog](https://www.pgbouncer.org/changelog.html)（1.26.2 为 2026-12-15，1.24.1 为 2025-04-16，1.6 为 2015-08-01）
- [`d297aaa8` Reject NULL auth_query passwords instead of storing "md5" sentinel](https://github.com/pgbouncer/pgbouncer/commit/d297aaa800)
- [`8b0b641b` Reject SCRAM login with an empty stored password](https://github.com/pgbouncer/pgbouncer/commit/8b0b641b06)
- [`f9db4228` Don't release a server while its client is forwarding a packet](https://github.com/pgbouncer/pgbouncer/commit/f9db42283e)
- [`35a8a576` auth_user support](https://github.com/pgbouncer/pgbouncer/commit/35a8a5768c68da946689fb31bc6a0867e62edfc6)（2012-01-18）
