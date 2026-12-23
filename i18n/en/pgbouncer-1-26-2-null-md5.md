---
title: "Reading the fix commits in PgBouncer 1.26.2"
emoji: "🪪"
topics: ["postgresql", "pgbouncer", "セキュリティ", "oss", "考察"]
published_at: "2026-12-24"
---

PgBouncer 1.26.2, released on December 15, contains ten vulnerability fixes. The release is subtitled "Ten for the price of one." I read the changelog and the ten fix commits, then followed one of them back to the commit that introduced the bug in 2012: when PgBouncer is set up to ask the database for passwords (`auth_query`), users who should have had no password could log in with the string `md5`.

> The value `md5` was written as one that "nothing will ever match." As far as I can tell from the code, **it was matchable in the very commit that introduced it**. Then, in 2025, the fix for a different vulnerability sent expired users to that value in every setup using the default `auth_query`. The test added with that fix checked only that an expired user's old password was refused, and it passed. I think a refusal should be written as a branch, not as a value.

---

## In plain words

PgBouncer is a receptionist that sits between an app and its database (PostgreSQL). It looks up each visitor's name in a register and lets them in if their password is right. Instead of keeping its own register, it can be set to ask the database each time. This story applies when it is set to ask.

For some people, the password field comes back empty: people who never had a password and, with the standard way of asking, people whose password has expired. To turn them away, the receptionist wrote the three letters "md5" in the field, as a mark that nobody's password would match. But the part that compares passwords read it as an ordinary password. So anyone who knew such a person's name could say "md5" and get past the desk.

The December 15 release closes this hole, along with nine others. If you use PgBouncer, upgrade to 1.26.2 before you worry about the details. This article is about why a mark that could never match did match, and why the tests did not notice.

## About this article

This is what I read:

- The 1.26.2 section of the [PgBouncer changelog](https://www.pgbouncer.org/changelog.html) (2026-12-15)
- In the [diff from 1.26.1 to 1.26.2](https://github.com/pgbouncer/pgbouncer/compare/pgbouncer_1_26_1...pgbouncer_1_26_2), the ten commits out of twenty that carry a CVE (a vulnerability's serial number)
- The relevant code in 1.24.0, 1.24.1 and 1.26.1, and [`35a8a576`](https://github.com/pgbouncer/pgbouncer/commit/35a8a5768c68da946689fb31bc6a0867e62edfc6) from 2012

I have not reproduced any of the vulnerabilities. I did not build PgBouncer or start a database. Everything below comes from reading code and documentation.

## The "impossible" value was a three-character plaintext password

PgBouncer can keep user passwords in a local file, or it can fetch them from PostgreSQL. The query it uses for that is `auth_query`. When the password column came back NULL (no value), 1.26.1 did this:

```c
/*
 * NULL - set an md5 password with an impossible value,
 * so that nothing will ever match
 */
password = "md5";
length = 3;
```

An MD5 password stored by PostgreSQL is 35 characters long: `md5` followed by 32 more. No MD5 password stops at three characters, so nothing can match it. That appears to be the reasoning.

The comparing side does not read it that way. In 1.26.1, `get_password_type()` calls a string MD5 only if it starts with `md5`, is exactly 35 characters long, and has the right characters in the rest. Anything else is checked for SCRAM (the newer storage format), and if it is not that either, it is plaintext. The three-character `md5` becomes the plaintext password "md5".

The fix commit, [`d297aaa8`](https://github.com/pgbouncer/pgbouncer/commit/d297aaa800), says so briefly:

> That assumption was wrong.

![Sumi pushes a key-shaped tag marked md5 into a keyhole-shaped door, while hands on the other side hold up tags of the same shape](/images/pgbouncer-1-26-2-null-md5/en/01-key-shaped-tag.webp)

## It already matched in 2012

My first guess was that support for plaintext or SCRAM had been added later and had broken an assumption that used to be true. That is a common story. The source of the introducing commit says otherwise.

`35a8a576` was authored on January 18, 2012. At that point the check looked like this:

```c
#define isMD5(passwd) (memcmp(passwd, "md5", 3) == 0 \
		&& strlen(passwd) == MD5_PASSWD_LEN)
```

The length condition is already there. The comparing function, for `plain`, runs `strcmp` on the stored value and the input as they are. For `md5`, it treats a stored value that fails `isMD5` as plaintext, computes its MD5, and then compares. On either path, a stored "md5" matches an input of "md5".

The commit message says:

> Tested with trust and md5 auth_types only.

So the `md5` method was tested, probably with users who had a password. The message does not say whether anyone typed "md5" for a user whose password was NULL.

According to the changelog, the affected versions are 1.6.0 through 1.26.1. Version 1.6 came out on August 1, 2015, so the bug shipped for about eleven years and four months. Counting from 2012 gives a longer figure, but for those first three and a half years the code was not in a stable release.

## A 2025 fix sent expired users there

The set of people who fell into this hole changed over those eleven years.

In 1.24.0 the default `auth_query` was `SELECT usename, passwd FROM pg_shadow WHERE usename=$1`. It does not look at the expiry column. It returned NULL only for users with no password set.

Ignoring the expiry date was a vulnerability of its own: an expired password still got you through PgBouncer. That is CVE-2025-2291. In 1.24.1, released on April 16, 2025, the default query became:

```sql
SELECT rolname, CASE WHEN rolvaliduntil < now() THEN NULL ELSE rolpassword END
FROM pg_authid WHERE rolname=$1 AND rolcanlogin
```

If the password has expired, return NULL. As SQL, that is the right fix. But NULL led to that same `md5`. The three letters are still there in the 1.24.1 source.

So in setups using the default query, the treatment of expired users changed like this:

| Version | With the old password | With `md5` |
| --- | --- | --- |
| 1.24.0 | Let in (CVE-2025-2291) | Refused |
| 1.24.1–1.26.1 | Refused | **Let in** (CVE-2026-145678) |
| 1.26.2 | Refused | Refused |

I assembled this table from the changelog and the source. The right-hand cell for 1.24.0 is my reading: the stored value is the real password, so it does not match `md5` (unless the password itself is "md5"). A setup that stayed on an older version and only swapped in the new `auth_query` behaves like the middle row.

The old password is known to its owner and perhaps a few people around them. Anyone who knows the name can type `md5`. For expired users, the fix widened the group of people who could get in.

![Sumi pulls a railway switch, and carts carrying hourglasses take the new 1.24.1 track toward an open door marked md5](/images/pgbouncer-1-26-2-null-md5/en/02-switch-track.webp)

## There was a test, and it passed

`test/test_auth.py` in 1.24.1 has a test for expiry:

```python
pg.sql("ALTER USER someuser VALID UNTIL '1999-01-01'")

with pytest.raises(
    psycopg.OperationalError, match="password authentication failed"
):
    bouncer.test(user="someuser", password="anypasswd")
```

`anypasswd` is this user's real password. The test sets the expiry to 1999 and checks that the real password is refused. As a regression test (one that watches for the same bug coming back), it is a sound response to the reported vulnerability. It was still there in the same form in 1.26.1.

What it checks, though, is "the old password does not get in." It does not check "no password gets in." When a refusal is expressed as a value, those are different things. In code like this, which will also read a stored value as plaintext, any fixed value you put there creates an input that matches it.

The tests in 1.26.2 try both `md5` and `anypasswd`, for both passwordless and expired users.

## An empty string alone would have fallen into the hole next door

The fix in 1.26.2 changes `password = "md5"` to `password = ""`. It looks like swapping one value for another. It is enough only because of the commit just before it:

> This commit depends on that previous commit: without it, an empty stored password would be accepted by SCRAM.

That previous commit, [`8b0b641b`](https://github.com/pgbouncer/pgbouncer/commit/8b0b641b06), is another of the ten (CVE-2026-145680). The `plain` and `md5` comparisons had a branch that refused an empty stored value. The SCRAM entry point did not. A user whose stored value was empty could get in with an empty password.

Had the empty-string change gone in alone, setups with `auth_type = scram-sha-256` would only have seen the magic word change from "md5" to nothing at all. The two have different numbers and different reporters, but they had to land in the right order.

## Which ones apply to your setup

I rearranged the ten by the condition that exposes you, using the changelog's descriptions. The higher the row, the sooner I would check it. Where no version is given, see the changelog.

| Condition | CVE (2026-) | What happens |
| --- | --- | --- |
| Transaction or statement pooling | 145683 | With one valid login, a client can run SQL as another user |
| `auth_query` in use (`plain` / `md5` / `scram-sha-256`) | 145678 | The `md5` login described above |
| `auth_query` in use (`plain` / `trust` / `cert` / `peer`) | 145682 | The logged-in client's SQL runs with the privileges of `auth_user` |
| `scram-sha-256`, with a user whose stored password is empty | 145680 | Login with an empty password |
| `auth_type = hba`, with an `ldap` rule for non-replication connections (1.25.0 and later) | 145679 | The wrong rule is applied to replication connections, letting an unauthenticated client log in as a user not in `auth_file` |
| `log_connections` enabled (the default; 1.23.0 and later) | 145687 | A client that has not logged in can trigger a read of freed memory, possibly a crash |
| Plaintext password authentication, with a user whose stored value is a SCRAM secret | 145686 | An overlong password makes the whole process stop responding; it can crash if `max_packet_size` was raised |
| Removing a database with `KILL` or a config reload | 145684 | Use of freed memory, possibly a crash |
| Prepared statement support enabled (1.21.0 and later) | 145681 | A double free when memory runs out |
| Connecting to a malicious server | 145685 | A buffer overflow of up to 45 bytes |

I did not put the `md5` bug first because the condition for 145683 is broad. Transaction pooling is a likely choice for anyone who installs PgBouncer to share connections (the default is session). While a client is still partway through sending a large packet, PgBouncer hands the server connection back, and the remaining bytes flow into whichever connection uses that slot next. The commit says this works with "no timing race," so it does not depend on lucky timing. As for its age: "The condition dates back to the initial revision (2007)." That is older than `md5`.

The changelog says the default session pooling mode is not affected by 145683. The same commit also changes what happens when a client disconnects mid-packet, session mode included. That is not a statement that the same attack works in session mode. Even so, other bugs on the list do apply to session setups, so it is no reason to skip the upgrade.

![Sumi swings a wide pipe from box A to box B, and the rest of a long strip of paper that was still in transit pours into box B](/images/pgbouncer-1-26-2-null-md5/en/03-half-parcel.webp)

## My view

What I take away is not that `md5` was a poor choice of value. With comparison code built like this, a different fixed value could have opened the same kind of hole.

A "value that never matches" needs every path on the comparing side to honor that promise, and those paths live outside the place where the value is written. With `md5`, the comparing function did not know about the promise. With an empty string, the SCRAM entry point did not. The promise existed only in a comment. Even within the same file, there is no guarantee that whoever changes the comparing function will read it.

So I think "has no password" is better held as a state than as a value: keep a "no password" flag, and branch and refuse before any password comparison starts. PgBouncer already has a flag called `mock_auth` for users who do not exist, and `check_client_passwd()` looks at it first and refuses.

That flag cannot simply be reused, though. In 1.26.1, `mock_auth` also refuses logins that involve no password, such as certificate authentication. Legitimate users who have no password and log in with a certificate would be locked out. What is needed is a "no password" state that is separate from "no such user."

What 1.26.2 chose was to store an empty string and have each receiving path refuse it. If the commit message is right, that closes the NULL case. But if another path that compares passwords is ever added, it will need its own line refusing an empty value. The diff is smaller than adding a new state would be, and I think that is a reasonable choice for a security fix. The commit does not say whether that was the reason.

The other lesson is about tests. When we write a test for a refusal, we feed it the input that used to work. The 1.24.1 test did that. It tells you only that this one input is refused. A refusal test should also be fed **the very value you wrote to represent the refusal**. If the sentinel (a value given a special meaning) is `md5`, type `md5`. That is one extra case, and with it the test should have failed in April 2025.

To look for this in your own code, search for assignments such as `"!"`, `"x"`, `"*"`, `"invalid"`, `-1` or `"0000-00-00"` with a comment calling the value impossible. When you find one, try entering that exact value.

## What I have not verified

- An actual login. What happens to the connection to PostgreSQL after `md5` gets you past PgBouncer should depend on configuration, and I did not look into it
- My judgment that the 2012 code "matches" comes from reading the comparing function. I did not run that version
- Whether any of the ten was exploited. I found nothing about exploitation in the changelog or the commits

Eight of the ten are credited in the commits to "Anthropic OSS program (@oss-scanner)." The `md5` bug is one of the other two, and was reported by Wangda Tan (@wangdatan).

## Sources

- [PgBouncer changelog](https://www.pgbouncer.org/changelog.html) (1.26.2 on 2026-12-15, 1.24.1 on 2025-04-16, 1.6 on 2015-08-01)
- [`d297aaa8` Reject NULL auth_query passwords instead of storing "md5" sentinel](https://github.com/pgbouncer/pgbouncer/commit/d297aaa800)
- [`8b0b641b` Reject SCRAM login with an empty stored password](https://github.com/pgbouncer/pgbouncer/commit/8b0b641b06)
- [`f9db4228` Don't release a server while its client is forwarding a packet](https://github.com/pgbouncer/pgbouncer/commit/f9db42283e)
- [`35a8a576` auth_user support](https://github.com/pgbouncer/pgbouncer/commit/35a8a5768c68da946689fb31bc6a0867e62edfc6) (2012-01-18)
