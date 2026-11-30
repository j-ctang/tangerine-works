#!/usr/bin/env bash
# Run check-pr-evidence.sh against sample PR descriptions.
# Exits nonzero if any case gets the wrong result.
set -euo pipefail

check="$(dirname "$0")/check-pr-evidence.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fence='```'
failures=0

# case NAME WANT_EXIT WANT_TEXT FILES [ABSENT_TEXT] (description on stdin)
case_() {
  local name=$1 want=$2 text=$3 files=$4 absent=${5:-} got=0
  printf '%b' "$files" > "$tmp/files"
  "$check" "$tmp/files" > "$tmp/out" 2>&1 || got=$?
  if [ "$got" -eq "$want" ] && grep -qF -- "$text" "$tmp/out" &&
    { [ -z "$absent" ] || ! grep -qF -- "$absent" "$tmp/out"; }; then
    echo "ok   $name (exit $got)"
  else
    echo "FAIL $name: want exit $want with \"$text\", got exit $got:"
    sed 's/^/     /' "$tmp/out"
    failures=$((failures + 1))
  fi
}

code='src/app.sh\nREADME.md\n'
docs='README.md\ndocs/guide.md\n'
att='https://github.com/user-attachments/assets/0b1c2d3e-aaaa-bbbb-cccc-000000000000'

# Structure

case_ "no evidence section" 1 "No Evidence section" "$code" <<EOF
## Summary

- Add login. Tested, all passed.
EOF

case_ "empty Evidence section" 1 "The Evidence section is empty" "$code" <<EOF
## Summary

- Add login.

## Evidence

## Commit History

- Add login
EOF

case_ "template comment only" 1 "The Evidence section is empty" "$code" <<EOF
## Evidence

<!-- Paste screenshots or command output here.
     Result: passed
     ![x](${att}) -->

## Commit History
EOF

case_ "heading inside output is not a section" 1 "No Evidence section" "$code" <<EOF
## Summary

${fence}
# Evidence
Result: passed
${fence}
EOF

case_ "heading inside comment is not a section" 1 "No Evidence section" "$code" <<EOF
<!--
## Evidence
Result: passed
-->
EOF

case_ "Result line inside output does not count" 1 "no Result line" "$code" <<EOF
## Evidence

${fence}
\$ make test
Result: passed
${fence}
EOF

case_ "image after section ends" 1 "no screenshot" "$code" <<EOF
## Evidence

Result: passed

## Notes

![x](${att})
EOF

case_ "subheadings stay in section" 0 "OK:" "$code" <<EOF
## Before/After

### Before

Fails as reported.

### After

<img width="400" src="${att}">

Result: passed
EOF

case_ "Windows line endings" 0 "OK:" "$code" <<EOF
$(printf '## Evidence\r\n\r\nResult: passed\r\n\r\n%s\r\n$ make test\r\nall 4 tests ran\r\n%s\r\n' "$fence" "$fence")
EOF

case_ "empty description" 1 "No Evidence section" "$code" < /dev/null

# Accepted proof

case_ "GitHub screenshot" 0 "OK:" "$code" <<EOF
## Before/After

Sign in, reload, still signed in.

![after reload](${att})

Result: passed
EOF

case_ "user-images screenshot" 0 "OK:" "$code" <<EOF
## Evidence

![x](https://user-images.githubusercontent.com/123/456-abc.png)
Result: passed
EOF

case_ "private-user-images screenshot" 0 "OK:" "$code" <<EOF
## Evidence

<img src="https://private-user-images.githubusercontent.com/123/456-abc.png?jwt=x">
Result: passed
EOF

case_ "GitHub video link" 0 "OK:" "$code" <<EOF
## Evidence

${att/assets/files}

**Result:** passed
EOF

case_ "command output" 0 "OK:" "$code" <<EOF
## Evidence

Restart keeps the item.

${fence}
\$ ./verify-workflow app restart
ok: item still listed after restart
${fence}

- Result: Passed.
EOF

case_ "docs-only with prose" 0 "docs-only change" "$docs" <<EOF
## Before/After

Reread both files in full; every link resolves.

Result: passed
EOF

# Fake proof on a code change

case_ "prose only" 1 "no screenshot, recording, or command output" "$code" <<EOF
## Evidence

I ran the tests and they all passed.

Result: passed
EOF

case_ "empty image" 1 "no screenshot" "$code" <<EOF
## Evidence

![](x)

Result: passed
EOF

case_ "image on another host" 1 "no screenshot" "$code" <<EOF
## Evidence

![after](https://example.com/after.png)

Result: passed
EOF

case_ "host hidden in query string" 1 "no screenshot" "$code" <<EOF
## Evidence

![after](https://example.com/a.png?u=https://github.com/user-attachments/assets/abc)

Result: passed
EOF

case_ "lookalike host" 1 "no screenshot" "$code" <<EOF
## Evidence

![after](https://github.com.example.com/user-attachments/assets/abc)

Result: passed
EOF

case_ "img tag without src" 1 "no screenshot" "$code" <<EOF
## Evidence

<img src=>

Result: passed
EOF

case_ "bare video tag" 1 "no screenshot" "$code" <<EOF
## Evidence

<video>

Result: passed
EOF

case_ "attachment link without id" 1 "no screenshot" "$code" <<EOF
## Evidence

![x](https://github.com/user-attachments/assets/)

Result: passed
EOF

case_ "Loom link no longer counts" 1 "no screenshot" "$code" <<EOF
## Evidence

https://www.loom.com/share/0123456789abcdef

Result: passed
EOF

case_ "attachment link inside inline code" 1 "no screenshot" "$code" <<EOF
## Evidence

\`![x](${att})\`

Result: passed
EOF

case_ "output block with only ok" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}
ok
${fence}

Result: passed
EOF

case_ "output block with only a dot" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}
.
${fence}

Result: passed
EOF

case_ "output block with command but no output" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}
\$ make test
${fence}

Result: passed
EOF

case_ "output block with output before command" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}
all good
\$ make test
${fence}

Result: passed
EOF

case_ "output block with only commands" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}
\$ make build
\$ make test
${fence}

Result: passed
EOF

case_ "empty code block" 1 "no screenshot" "$code" <<EOF
## Evidence

${fence}

${fence}

Result: passed
EOF

case_ "unclosed code block" 1 "no screenshot" "$code" <<EOF
## Evidence

Result: passed

${fence}
\$ make test
all good
EOF

# Result line

case_ "no Result line" 1 "no Result line" "$code" <<EOF
## Evidence

${fence}
\$ ./verify-tests
12 tests ran
${fence}
EOF

case_ "Result failed" 1 "A failing result cannot merge" "$code" <<EOF
## Evidence

${fence}
\$ make test
FAIL: login
${fence}

Result: failed.
EOF

case_ "Result inconclusive" 1 "An inconclusive result cannot merge" "$code" <<EOF
## Evidence

${fence}
\$ make test
could not start the server
${fence}

Result: Inconclusive
EOF

case_ "Result not passed" 1 "must say" "$code" <<EOF
## Evidence

${fence}
\$ make test
12 tests ran
${fence}

Result: not passing yet
EOF

case_ "Result empty" 1 "must say" "$code" <<EOF
## Evidence

${fence}
\$ make test
12 tests ran
${fence}

Result:
EOF

case_ "prose about passing is not a Result" 1 "no Result line" "$code" <<EOF
## Evidence

${fence}
\$ make test
12 tests ran
${fence}

I have not checked whether it passed.
EOF

case_ "last Result line decides" 1 "A failing result cannot merge" "$code" <<EOF
## Evidence

${fence}
\$ make test
12 tests ran
${fence}

Result: passed
Result: failed
EOF

case_ "docs-only needs Result too" 1 "no Result line" "$docs" <<EOF
## Evidence

Reread both files; every link resolves.
EOF

case_ "docs-only failed result" 1 "A failing result cannot merge" "$docs" <<EOF
## Evidence

Two links are dead.

Result: failed
EOF

# File names are untrusted

case_ "file name cannot be a workflow command" 1 "Not docs-only" '::warning::x.sh\nREADME.md\n' '::warning::' <<EOF
## Evidence

Result: passed
EOF

case_ "file name cannot stop commands" 1 "Not docs-only" '::stop-commands::x\nREADME.md\n' '::stop-commands::' <<EOF
## Evidence

Result: passed
EOF

case_ "rename from code to Markdown is code" 1 "Not docs-only" 'notes.md\nscripts/notes.sh\n' <<EOF
## Evidence

Checked the rendered page.

Result: passed
EOF

case_ "empty file list fails closed" 1 "No changed paths read" '' <<EOF
## Evidence

Result: passed
EOF

if [ "$failures" -gt 0 ]; then
  echo "${failures} case(s) failed."
  exit 1
fi
echo "All cases passed."
