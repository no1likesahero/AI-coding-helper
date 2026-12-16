# ⌨️ ASCII Fundamentals

*(Available in English; translations tracked in `docs/<lang>/ascii.md`.)*

## What is ASCII?

**ASCII** (American Standard Code for Information Interchange) is a character
encoding standard that assigns a numeric code (0–127) to each character:
letters, digits, punctuation, and control codes. It uses **7 bits** per
character, so a plain ASCII byte is always `0xxxxxxx` (values 0–127).

The character set has three groups:

| Range | Codes | Contents |
|-------|-------|----------|
| Control | 0–31, 127 | Non-printable codes: NUL (0), LF/newline (10), CR (13), ESC (27) |
| Digits & punctuation | 32–64, 91–96, 123–126 | Space (32), `!`–`/`, `:`–`@`, `[`–`` ` ``, `{`–`~` |
| Letters | 65–90 (A–Z), 97–122 (a–z) | Uppercase and lowercase |

## How it works

Every character is just a number, which makes text processing predictable:

- `'A'` = **65**, `'a'` = **97** — uppercase is exactly **32 less** than
  lowercase (`ord('a') - 32 == ord('A')`)
- `'0'` = **48**, so digits are contiguous: `'5' - '0' == 5`
- Space = **32**; printable characters run from 32 to 126
- Anything above 127 is **not** ASCII — that is where UTF-8 extensions
  (é, 中文, 🛡️) live, and where encoding bugs start

```python
# Inspecting and building characters
ord('A')        # 65
chr(127)        # '\x7f' (DEL, a control character)

# Case conversion by offset — the classic ASCII trick
upper = chr(ord(c) - 32) if 'a' <= c <= 'z' else c

# Checking input is safe ASCII (a common validation step)
def is_ascii(s: str) -> bool:
    return all(ord(ch) < 128 for ch in s)
```

```bash
# View the full table on any Unix-like system
man ascii
```

## Why it matters for safe coding

- **Input validation** — reject or strip non-ASCII input where a protocol or
  field requires it (headers, filenames, identifiers).
- **Homoglyph attacks** — attackers substitute look-alike Unicode characters
  (e.g., Cyrillic `а` for Latin `a`, codepoint 1073 vs 97). ASCII-only checks
  catch these.
- **Portability** — ASCII-only filenames, identifiers, and config files avoid
  mojibake across systems and locales.
- **Protocol constraints** — HTTP headers, CSV, and many wire formats are
  defined as ASCII-only; non-ASCII bytes cause silent corruption or
  injection if not encoded properly.

## Practical ways to learn

1. **Browse a reference table** — [asciitable.com](https://www.asciitable.com)
   or the
   [Wikipedia ASCII article](https://en.wikipedia.org/wiki/ASCII) — both list
   every code with its symbol and name.
2. **Play with a converter** — enter text at
   [ascii-code.com](https://www.ascii-code.com) to see decimal, hex, binary,
   and octal values side by side.
3. **Memorize the anchor points**, not all 128 codes: `0`=NUL, `10`=LF,
   `32`=space, `48`='0', `65`='A', `97`='a'. Everything else derives from
   these six.
4. **Experiment in a REPL** — `ord()`, `chr()`, and `bytes` literals make the
   mapping tangible in minutes.
5. **Read the control characters** — run `man ascii` and learn why files end
   with a newline (10) and why terminals beep (7, BEL).
