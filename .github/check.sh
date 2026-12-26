#!/usr/bin/env bash
# Checks everything in site/ before it can go live.
set -u
cd "${1:-site}" || exit 1
bad=0
fail() { echo "::error::$1"; bad=1; }

for page in index.html 404.html; do [ -s "$page" ] || fail "$page is missing"; done

while IFS= read -r -d '' path; do
  file="${path#./}"
  size=$(wc -c < "$path")
  [ -L "$path" ] && fail "$file is a shortcut, not a file"
  [ "$size" -gt 0 ] || fail "$file is empty"
  [ "$size" -le $((25 * 1024 * 1024)) ] || fail "$file is larger than 25 MB"
  case "$file" in
    */*) fail "$file is in a folder" ;;
    *.html) tail -c 200 "$path" | grep -qi '</html>' || fail "$file is not a complete page" ;;
    *.mp4) [ "$(head -c 8 "$path" | tail -c 4)" = "ftyp" ] || fail "$file is not a video" ;;
    bricolage.woff2) ;;
    *) fail "$file is not a web page or a video" ;;
  esac
done < <(find . ! -type d -print0)

[ "$bad" -eq 0 ] && echo "Everything in site/ is fine."
exit "$bad"
