#!/usr/bin/env bash
# Run check-pr-evidence.sh against sample PR descriptions.
# Exits nonzero if any case gets the wrong result.
set -euo pipefail

check="$(dirname "$0")/check-pr-evidence.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fence='```'
failures=0

# case NAME WANT_EXIT WANT_TEXT FILES (description on stdin)
case_() {
  local name=$1 want=$2 text=$3 files=$4 got=0
  printf '%b' "$files" > "$tmp/files"
  "$check" "$tmp/files" > "$tmp/out" 2>&1 || got=$?
  if [ "$got" -eq "$want" ] && grep -qF -- "$text" "$tmp/out"; then
    echo "ok   $name (exit $got)"
  else
    echo "FAIL $name: want exit $want with \"$text\", got exit $got:"
    sed 's/^/     /' "$tmp/out"
    failures=$((failures + 1))
  fi
}

code='src/app.sh\nREADME.md\n'
docs='README.md\ndocs/guide.md\n'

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

case_ "screenshot" 0 "OK:" "$code" <<EOF
## Before/After

Sign in, reload, still signed in. Passed.

![after reload](https://github.com/user-attachments/assets/0b1c2d3e-aaaa-bbbb-cccc-000000000000)
EOF

case_ "command output" 0 "OK:" "$code" <<EOF
## Evidence

Restart keeps the item. Result: passed.

${fence}
\$ ./verify-workflow app restart
ok: item still listed after restart
${fence}
EOF

case_ "docs-only with prose" 0 "docs-only change" "$docs" <<EOF
## Before/After

Reread both files in full; every link resolves. Passed.
EOF

case_ "code with prose only" 1 "no screenshot, recording, or command output" "$code" <<EOF
## Evidence

I ran the tests and they all passed.
EOF

case_ "no result stated" 1 "does not state the result" "$code" <<EOF
## Evidence

${fence}
\$ ./verify-tests
12 tests
${fence}
EOF

case_ "empty code block" 1 "no screenshot, recording, or command output" "$code" <<EOF
## Evidence

Passed.

${fence}

${fence}
EOF

case_ "template comment only" 1 "The Evidence section is empty" "$code" <<EOF
## Evidence

<!-- Paste screenshots or command output here.
     State whether it passed. -->

## Commit History
EOF

case_ "heading inside output is not a section" 1 "No Evidence section" "$code" <<EOF
## Summary

${fence}
# Evidence
![x](https://example.com/x.png) passed
${fence}
EOF

case_ "image after section ends" 1 "no screenshot" "$code" <<EOF
## Evidence

Passed.

## Notes

![x](https://example.com/x.png)
EOF

case_ "subheadings stay in section" 0 "OK:" "$code" <<EOF
## Before/After

### Before

Fails as reported.

### After

<img width="400" src="https://github.com/user-attachments/assets/1234">
EOF

case_ "Windows line endings" 0 "OK:" "$code" <<EOF
$(printf '## Evidence\r\n\r\nPassed.\r\n\r\n%s\r\n$ make test\r\nok\r\n%s\r\n' "$fence" "$fence")
EOF

case_ "rename from code to Markdown is code" 1 "Not docs-only" 'notes.md\nscripts/notes.sh\n' <<EOF
## Evidence

Checked the rendered page. Passed.
EOF

case_ "empty file list fails closed" 1 "No changed paths read" '' <<EOF
## Evidence

Passed.
EOF

case_ "empty description" 1 "No Evidence section" "$code" < /dev/null

if [ "$failures" -gt 0 ]; then
  echo "${failures} case(s) failed."
  exit 1
fi
echo "All cases passed."
