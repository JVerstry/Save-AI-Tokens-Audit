#!/usr/bin/env bash
# Generate skills/save-tokens-audit/ from the current audit prompt.
#
# The audit prompt (a single .txt file) stays the canonical, portable source.
# The skill is derived from it: SKILL.md holds the role, the audit sequence,
# an index of sections with a "read when" condition, and the output rules;
# each audit section becomes its own file, so sections that do not apply to a
# project are never loaded. The generated files are never edited by hand:
# change the prompt (or scripts/skill-src/) and regenerate.
#
# Usage (run from the repository root):
#   scripts/build-skill.sh [prompt-file]           regenerate the skill
#   scripts/build-skill.sh --check [prompt-file]   exit 1 if the committed
#                                                  skill differs from a fresh
#                                                  build (is stale); writes
#                                                  nothing
# Without a prompt-file, the highest-numbered 'Save Tokens Audit v*.txt' at the
# repository root is used.
#
# Written in pure bash, and assembling every file in memory, on purpose: on
# Windows (Git Bash) each subprocess and each file write is slow. Nothing is
# written until the whole skill has been built and validated.

set -euo pipefail

CHECK=0
if [ "${1:-}" = "--check" ]; then CHECK=1; shift; fi

if [ ! -f scripts/build-skill.sh ]; then
  echo "Error: run this from the repository root." >&2
  exit 1
fi

SRC="${1:-}"
if [ -z "$SRC" ]; then
  # Highest version among the prompt files at the root, compared field by field
  # (so v10.0 beats v9.1), without spawning ls/sort/tail.
  best_ver=
  for f in "Save Tokens Audit v"*.txt; do
    [ -f "$f" ] || continue
    v=${f#"Save Tokens Audit v"}
    v=${v%.txt}
    if [ -z "$SRC" ]; then
      SRC=$f; best_ver=$v; continue
    fi
    IFS=. read -r -a a <<< "$v"
    IFS=. read -r -a b <<< "$best_ver"
    for ((j = 0; j < ${#a[@]} || j < ${#b[@]}; j++)); do
      x=${a[j]:-0}; y=${b[j]:-0}
      if [[ $x =~ ^[0-9]+$ && $y =~ ^[0-9]+$ ]]; then
        if [ "$x" -gt "$y" ]; then SRC=$f; best_ver=$v; break; fi
        if [ "$x" -lt "$y" ]; then break; fi
      fi
    done
  done
fi
if [ -z "$SRC" ] || [ ! -f "$SRC" ]; then
  echo "Error: no 'Save Tokens Audit v*.txt' found at the repository root." >&2
  exit 1
fi

HEAD_TPL=scripts/skill-src/head.md
TRIGGERS=scripts/skill-src/triggers.txt
for f in "$HEAD_TPL" "$TRIGGERS"; do
  [ -f "$f" ] || { echo "Error: missing $f" >&2; exit 1; }
done
SKILL_DIR=skills/save-tokens-audit

# Read the prompt with line endings normalised (strip a trailing CR from each line).
mapfile -t L < "$SRC"
L=("${L[@]%$'\r'}")
N=${#L[@]}

# The version header is always line 3: "Version X.Y".
VERSION=
if [[ ${L[2]:-} =~ ^Version\ ([0-9][0-9.]*)$ ]]; then VERSION=${BASH_REMATCH[1]}; fi
if [ -z "$VERSION" ]; then
  echo "Error: line 3 of '$SRC' is not 'Version X.Y'." >&2
  exit 1
fi

# A header is a line followed by a line of dashes. Find the numbered section
# headers, the ROLE & CONSTRAINTS block and the FINAL OUTPUT FORMAT block.
hdr=()
role=-1
final=-1
for ((i = 0; i < N - 1; i++)); do
  if [[ ${L[i + 1]} =~ ^-+$ ]]; then
    if [[ ${L[i]} =~ ^[0-9]+\.\ [A-Z] ]]; then
      hdr+=("$i")
    elif [[ ${L[i]} == "ROLE & CONSTRAINTS" ]]; then
      role=$i
    elif [[ ${L[i]} == "FINAL OUTPUT FORMAT" ]]; then
      final=$i
    fi
  fi
done
COUNT=${#hdr[@]}
if [ "$role" -lt 0 ] || [ "$final" -lt 0 ] || [ "$COUNT" -eq 0 ]; then
  echo "Error: could not find ROLE & CONSTRAINTS, the numbered sections and FINAL OUTPUT FORMAT in '$SRC'." >&2
  exit 1
fi
for ((k = 0; k < COUNT; k++)); do
  num=${L[${hdr[k]}]%%.*}
  if [ "$num" -ne $((k + 1)) ]; then
    echo "Error: sections are not numbered 1..$COUNT in order (found $num at position $((k + 1)))." >&2
    exit 1
  fi
done

# trim STRING -> TRIMMED
trim() {
  local s=$1
  s="${s#"${s%%[![:space:]]*}"}"
  TRIMMED="${s%"${s##*[![:space:]]}"}"
}

# slugify STRING -> SLUG (lowercase, dashes for anything else)
slugify() {
  local s=${1,,}
  s=${s//[^a-z0-9]/-}
  while [[ $s == *--* ]]; do s=${s//--/-}; done
  s=${s#-}
  SLUG=${s%-}
}

# trim_end START END -> TE: END, minus trailing blank lines
trim_end() {
  TE=$2
  while [ "$TE" -ge "$1" ] && [[ -z "${L[TE]//[[:space:]]/}" ]]; do TE=$((TE - 1)); done
}

# The file being assembled, as an array of lines.
CUR=()

# add_range START END: append the prompt lines, minus trailing blank lines.
add_range() {
  trim_end "$1" "$2"
  local i
  for ((i = $1; i <= TE; i++)); do CUR+=("${L[i]}"); done
}

# add_toc START END: append the subsection headings of a section as list
# items. Two shapes occur in the prompt: a label line ending in a colon and
# followed by a bullet, and an inline label ("Flakiness: are flaky tests...")
# opening a paragraph after a blank line. A "Note:" or "Example" paragraph is
# not a heading. The first two lines of a section (header and dashes) are skipped.
add_toc() {
  trim_end "$1" "$2"
  local i l label
  for ((i = $1 + 2; i <= TE; i++)); do
    l=${L[i]}
    if [[ $l =~ ^[A-Z].*:$ ]] && [ "$i" -lt "$TE" ] && [[ ${L[i + 1]} == "- "* ]]; then
      CUR+=("- ${l%:}")
    elif [[ ${L[i - 1]} =~ ^[[:space:]]*$ ]] && [[ $l =~ ^[A-Z][^:.]*:\  ]] \
         && [[ $l != Note* && $l != Example* ]]; then
      label=${l%%:*}
      if [ "${#label}" -le 60 ]; then CUR+=("- $label"); fi
    fi
  done
}

# Generated files, held in memory until everything has been validated.
PATHS=()
CONTENTS=()

# finish PATH: store CUR as the content of PATH (relative to the skill dir).
finish() {
  local content
  printf -v content '%s\n' "${CUR[@]}"
  PATHS+=("$1")
  CONTENTS+=("$content")
  CUR=()
}

# Read the trigger table; it must cover exactly the sections of the prompt.
declare -A NAME WHEN
while IFS='|' read -r n name when; do
  trim "$n"; n=$TRIMMED
  case "$n" in '' | \#*) continue ;; esac
  trim "$name"; NAME[$n]=$TRIMMED
  trim "$when"; WHEN[$n]=$TRIMMED
done < "$TRIGGERS"
for ((k = 1; k <= COUNT; k++)); do
  if [ -z "${NAME[$k]:-}" ] || [ -z "${WHEN[$k]:-}" ]; then
    echo "Error: section $k has no complete line in $TRIGGERS (add: $k | display name | read-when condition)." >&2
    exit 1
  fi
done
for n in "${!NAME[@]}"; do
  if [ "$n" -gt "$COUNT" ] || [ "$n" -lt 1 ]; then
    echo "Error: $TRIGGERS has a line for section $n, but the prompt has $COUNT sections." >&2
    exit 1
  fi
done

# One file per section.
ROWS=()
for ((k = 0; k < COUNT; k++)); do
  s=${hdr[k]}
  if [ $((k + 1)) -lt "$COUNT" ]; then e=$((hdr[k + 1] - 1)); else e=$((final - 1)); fi
  trim_end "$s" "$e"
  body_lines=$((TE - s + 1))
  title=${L[s]#*. }
  title=${title% AUDIT}
  slugify "$title"
  printf -v file '%02d-%s.md' $((k + 1)) "$SLUG"

  CUR=()
  # Anthropic's guidance: a reference file over 100 lines opens with a table of contents.
  if [ "$body_lines" -gt 100 ]; then
    CUR+=("Contents of this section:")
    add_toc "$s" "$e"
    CUR+=("")
  fi
  off=${#CUR[@]}
  add_range "$s" "$e"

  # The section text must be a verbatim copy of the prompt.
  if [ $((${#CUR[@]} - off)) -ne "$body_lines" ]; then
    echo "Error: sections/$file has the wrong number of lines." >&2
    exit 1
  fi
  for ((i = 0; i < body_lines; i++)); do
    if [[ ${CUR[off + i]} != "${L[s + i]}" ]]; then
      echo "Error: sections/$file is not a verbatim copy of its prompt section (line $((i + 1)))." >&2
      exit 1
    fi
  done
  finish "sections/$file"
  ROWS+=("| $((k + 1)) | [${NAME[$((k + 1))]}](sections/$file) | ${WHEN[$((k + 1))]} |")
done

# SKILL.md: run instructions (from the template), the role and audit sequence,
# the section index, then the output rules.
mapfile -t H < "$HEAD_TPL"
for i in "${!H[@]}"; do
  line=${H[i]%$'\r'}
  line=${line//'{{VERSION}}'/$VERSION}
  line=${line//'{{COUNT}}'/$COUNT}
  if [[ $line == *'{{'* ]]; then
    echo "Error: $HEAD_TPL contains an unknown {{placeholder}} (line $((i + 1)))." >&2
    exit 1
  fi
  H[i]=$line
done
CUR=("${H[@]}" "")
add_range "$role" $((hdr[0] - 1))
CUR+=("" "" "SECTION INDEX" "-------------"
      "Read a section file when its \"Read when\" condition is met; skip it when plainly not met."
      "" "| # | Section | Read when |" "|---|---------|-----------|")
CUR+=("${ROWS[@]}")
CUR+=("" "")
add_range "$final" $((N - 1))
skill_lines=${#CUR[@]}
if [ "$skill_lines" -ge 500 ]; then
  echo "Error: SKILL.md is $skill_lines lines; keep it under 500 (move detail into section files)." >&2
  exit 1
fi
finish "SKILL.md"

if [ "$CHECK" = 1 ]; then
  # Compare with the committed skill; write nothing.
  stale=0
  committed=("$SKILL_DIR"/sections/*.md)
  [ "${#committed[@]}" -eq "$COUNT" ] || stale=1
  for idx in "${!PATHS[@]}"; do
    old=
    if [ -f "$SKILL_DIR/${PATHS[idx]}" ]; then
      IFS= read -r -d '' old < "$SKILL_DIR/${PATHS[idx]}" || true
    else
      stale=1
    fi
    [ "$old" == "${CONTENTS[idx]}" ] || stale=1
  done
  if [ "$stale" = 1 ]; then
    echo "Stale: $SKILL_DIR differs from a fresh build of '$SRC'. Run scripts/build-skill.sh." >&2
    exit 1
  fi
  echo "OK: $SKILL_DIR matches a fresh build of '$SRC' (version $VERSION)."
else
  rm -rf "$SKILL_DIR/sections" "$SKILL_DIR/SKILL.md"
  mkdir -p "$SKILL_DIR/sections"
  for idx in "${!PATHS[@]}"; do
    printf '%s' "${CONTENTS[idx]}" > "$SKILL_DIR/${PATHS[idx]}"
  done
  echo "Generated $SKILL_DIR from '$SRC' (version $VERSION): SKILL.md $skill_lines lines, $COUNT section files."
fi
