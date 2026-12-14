#!/bin/bash
# make-roster.sh: build a world's roster.txt from a class list.
#
#   cd ~/luanti
#   bash make-roster.sh class.txt data2
#   bash make-roster.sh class.txt data ~/luanti-hub/world     (a hub world: the world folder itself)
#
# class.txt has one student per line: first name, last name or last initial, then
# the computer number, for example "Eric Brown 7" or "Emma N 10". The second
# argument is the world's data folder: data (port 30000), data2 (30001), data3 (30002).
# This replaces the world's whole roster file. It says clearly if something is wrong.

class="${1:-class.txt}"
data="${2:-data}"
world="${3:-$data/worlds/world}"

if [ ! -f "$class" ]; then
  echo "I can't find $class in $(pwd)."
  echo "Text files in this folder:"
  ls ./*.txt 2>/dev/null || echo "  (none)"
  echo "Put your class list here, or give its full path."
  exit 1
fi
if [ ! -d "$world" ]; then
  echo "I can't find the world folder $world in $(pwd)."
  echo "World folders here:"
  ls -d data*/worlds/world 2>/dev/null || echo "  (none)"
  echo "A world folder only exists once that server has run at least once."
  exit 1
fi

tmp="$(mktemp)"
warn="$(mktemp)"
tr -d '\r' < "$class" | awk '
  NF >= 2 {
    comp = ""; n = NF
    if ($NF ~ /^[0-9]+$/) { comp = $NF; n = NF - 1 }
    if (n < 2) { print "  no last name or initial, skipped: " $0; next }
    name = toupper(substr($1,1,1)) tolower(substr($1,2)) toupper(substr($n,1,1))
    print name (comp != "" ? " " comp : "")
    next
  }
  NF == 1 { print "  only one word, skipped: " $0 }
' | awk -v warn="$warn" '/^  /{print > warn; next} {print}' > "$tmp"

if [ ! -s "$tmp" ]; then
  echo "No names were made from $class. Each line needs a first name, a last name or initial, and optionally a computer number, like: Eric Brown 7"
  cat "$warn"
  rm -f "$tmp" "$warn"
  exit 1
fi

cp "$tmp" "$world/roster.txt"
count="$(wc -l < "$tmp" | tr -d ' ')"
echo "Wrote $count names to $world/roster.txt:"
cat "$tmp"
if [ -s "$warn" ]; then
  echo
  echo "Skipped:"
  cat "$warn"
fi
dups="$(awk '{print $1}' "$tmp" | sort | uniq -d)"
if [ -n "$dups" ]; then
  echo
  echo "These names appear more than once. Edit them by hand (for example EricB2): "
  echo "$dups"
fi
rm -f "$tmp" "$warn"
