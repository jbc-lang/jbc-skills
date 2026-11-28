#!/bin/sh
# Check that every skill folder holds a SKILL.md whose frontmatter name
# matches the folder, and that the plugin and npm versions agree.

set -u
root=$(cd "$(dirname "$0")/.." && pwd)
failed=0

for dir in "$root"/skills/*/; do
  folder=$(basename "$dir")
  file="$dir/SKILL.md"
  if [ ! -f "$file" ]; then
    echo "FAIL $folder: no SKILL.md"; failed=1; continue
  fi
  if [ "$(sed -n 1p "$file")" != "---" ]; then
    echo "FAIL $folder: SKILL.md does not start with frontmatter"; failed=1; continue
  fi
  name=$(sed -n '2,/^---$/s/^name: *//p' "$file")
  description=$(sed -n '2,/^---$/s/^description: *//p' "$file")
  if [ "$name" != "$folder" ]; then
    echo "FAIL $folder: frontmatter name is '$name'"; failed=1
  elif [ -z "$description" ]; then
    echo "FAIL $folder: no description"; failed=1
  else
    echo "ok   $folder"
  fi
done

version() { sed -n 's/^  "version": "\(.*\)",$/\1/p' "$1"; }
npm_version=$(version "$root/package.json")
plugin_version=$(version "$root/.claude-plugin/plugin.json")
if [ "$npm_version" != "$plugin_version" ]; then
  echo "FAIL package.json is $npm_version but plugin.json is $plugin_version"
  failed=1
else
  echo "ok   version $npm_version"
fi

exit $failed
