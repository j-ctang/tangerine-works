#!/usr/bin/env bash
# Fail a PR whose description lacks inspectable evidence.
# Usage: check-pr-evidence.sh CHANGED_FILES < PR_DESCRIPTION
# CHANGED_FILES lists changed paths, one per line. Include old paths of renames.
# The description and file names are untrusted: this script never prints any
# of the description, and prints a file name only with unsafe characters
# replaced, so nothing in it can act as a workflow command.
set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 CHANGED_FILES < PR_DESCRIPTION" >&2
  exit 2
fi

if [ ! -r "$1" ]; then
  echo "::error::Cannot read the changed file list. The check cannot verify this PR."
  exit 1
fi

# A PR is docs-only when every changed path, old and new, ends in .md.
total=0
first_code=""
while IFS= read -r path || [ -n "$path" ]; do
  [ -z "$path" ] && continue
  total=$((total + 1))
  case "$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')" in
    *.md) ;;
    *) if [ -z "$first_code" ]; then first_code="$path"; fi ;;
  esac
done < "$1"

if [ "$total" -eq 0 ]; then
  echo "::error::No changed paths read. The check cannot verify this PR."
  exit 1
fi

# Scan the Evidence or Before/After sections. Prints:
# sections, has_text, has_media, has_output, result
# result: 0 no Result line, 1 passed, 2 failed, 3 inconclusive, 4 other.
# The last Result line decides.
scan=$(
  tr -d '\r' | awk '
    function fence_run(s,   c, n) {
      sub(/^ */, "", s)
      c = substr(s, 1, 1)
      if (c != "`" && c != "~") return ""
      n = 0
      while (substr(s, n + 1, 1) == c) n++
      return n >= 3 ? substr(s, 1, n) : ""
    }
    BEGIN { fence = ""; in_comment = 0; in_sec = 0; result = 0 }
    {
      line = $0

      # Inside a fenced block: count content, look for the closing fence.
      if (fence != "") {
        run = fence_run(line)
        rest = line
        sub(/^ *[`~]+/, "", rest)
        if (run != "" && substr(run, 1, 1) == substr(fence, 1, 1) && length(run) >= length(fence) && rest !~ /[^ \t]/) {
          # Command output counts only as a "$ command" line followed by
          # at least one non-empty line that is not itself a command.
          if (fence_in_sec && fence_out > 0) output = 1
          fence = ""
        } else if (line ~ /[^ \t]/) {
          if (line ~ /^[ \t]*\$ +[^ \t]/) fence_cmd = 1
          else if (fence_cmd) fence_out++
        }
        next
      }

      # Drop HTML comments, such as unfilled template hints.
      out = ""
      while (1) {
        if (in_comment) {
          i = index(line, "-->")
          if (i == 0) { line = ""; break }
          line = substr(line, i + 3)
          in_comment = 0
        }
        i = index(line, "<!--")
        if (i == 0) { out = out line; break }
        out = out substr(line, 1, i - 1)
        line = substr(line, i + 4)
        in_comment = 1
      }
      line = out

      run = fence_run(line)
      if (run != "") {
        fence = run
        fence_cmd = 0
        fence_out = 0
        fence_in_sec = in_sec
        if (in_sec) text = 1
        next
      }

      # ATX headings start, end, or nest within a section.
      h = line
      sub(/^ ? ? ?/, "", h)
      if (h ~ /^#+([ \t]|$)/) {
        level = 0
        while (substr(h, level + 1, 1) == "#") level++
        if (level <= 6) {
          title = tolower(substr(h, level + 1))
          sub(/[ \t]+#+[ \t]*$/, "", title)
          gsub(/^[ \t]+|[ \t:]+$/, "", title)
          gsub(/[ \t]*\/[ \t]*/, "/", title)
          if (title == "evidence" || title == "before/after") {
            in_sec = 1
            sec_level = level
            sections++
            next
          }
          if (in_sec && level <= sec_level) in_sec = 0
        }
      }

      if (!in_sec || line !~ /[^ \t]/) next
      text = 1
      l = tolower(line)

      # Media counts only when hosted on GitHub, with a non-empty id.
      # Inline code spans are ignored so they cannot hide a fake link.
      m = l
      gsub(/`[^`]*`/, "", m)
      if (m ~ /(^|[ \t(<"\047\[]|src=)https:\/\/(github\.com\/user-attachments\/(assets|files)\/[0-9a-z]|(private-)?user-images\.githubusercontent\.com\/[0-9a-z])/)
        media = 1

      # A Result line: optional list or quote marks and emphasis, then
      # "Result:" and a value. Only the first word of the value matters.
      r = l
      sub(/^[ \t>*+_-]+/, "", r)
      if (r ~ /^result[ \t]*(\*\*|__|[*_])?[ \t]*:/) {
        sub(/^result[^:]*:[ \t*_]*/, "", r)
        sub(/[^a-z].*$/, "", r)
        if (r == "passed") result = 1
        else if (r == "failed") result = 2
        else if (r == "inconclusive") result = 3
        else result = 4
      }
    }
    END { printf "%d %d %d %d %d\n", sections, text, media, output, result }
  '
)
read -r sections has_text has_media has_output result <<< "$scan"

if [ -z "$first_code" ]; then
  kind="docs-only"
  scope="docs-only change, ${total} Markdown file(s)"
else
  kind="code"
  scope="code change, ${total} file(s)"
fi

missing=()
if [ "$sections" -eq 0 ]; then
  missing+=("No Evidence section. Add a \"## Before/After\" or \"## Evidence\" heading to the PR description and put the proof under it.")
elif [ "$has_text" -eq 0 ]; then
  missing+=("The Evidence section is empty. Under it, show what was checked and state the result.")
else
  if [ "$kind" = code ] && [ "$has_media" -eq 0 ] && [ "$has_output" -eq 0 ]; then
    missing+=("The Evidence section has no screenshot, recording, or command output. Add an image or video uploaded to GitHub, or a fenced code block (\`\`\`) with a line starting with \"\$ \" for the command and at least one line of its output.")
  fi
  case "$result" in
    1) ;;
    0) missing+=("The Evidence section has no Result line. Add a line such as \"Result: passed\". Only \"passed\" can merge.") ;;
    2) missing+=("The Evidence section says Result: failed. A failing result cannot merge. Fix the change, or send it back to the owner.") ;;
    3) missing+=("The Evidence section says Result: inconclusive. An inconclusive result cannot merge. Get a conclusive run, or send it back to the owner.") ;;
    *) missing+=("The Result line must say \"passed\", \"failed\", or \"inconclusive\". Only \"passed\" can merge. A failing or inconclusive result cannot merge.") ;;
  esac
fi

if [ "${#missing[@]}" -gt 0 ]; then
  for m in "${missing[@]}"; do
    echo "::error::${m}"
  done
  echo "Scope: ${scope}."
  if [ "$kind" = code ]; then
    echo "Not docs-only because of:"
    # Untrusted: keep only safe characters so no line can be a workflow command.
    printf '  %s\n' "$(printf '%s' "$first_code" | cut -c1-200 | tr -c 'A-Za-z0-9._/+@-' '?')"
  fi
  echo "Edit the PR description to fix this. The check reruns on every edit."
  exit 1
fi

if [ "$has_media" -eq 1 ] || [ "$has_output" -eq 1 ]; then
  proof="screenshot, recording, or command output"
else
  proof="written evidence"
fi
echo "OK: Evidence section has ${proof} and Result: passed (${scope})."
