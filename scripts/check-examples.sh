#!/bin/sh
# Build every example in skills/jbc-program/examples with jbcc and run it.
#
# - An example with a NAME.stdout file must print exactly that.
# - Any other example is interactive: it gets "q" on stdin and must exit
#   with status 0 within 10 seconds.
#
# JBCC overrides the compiler command, for example JBCC=../jbcc/jbcc to test
# a local checkout. The default is the latest jbcc release from PyPI.

set -u

root=$(cd "$(dirname "$0")/.." && pwd)
examples="$root/skills/jbc-program/examples"
jbcc=${JBCC:-uvx jbcc}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Run "$@" with a time limit; portable to macOS, which has no timeout(1).
with_timeout() {
  perl -e 'alarm shift; exec @ARGV or die "exec: $!\n"' "$@"
}

failed=0
for source in "$examples"/*.b; do
  name=$(basename "$source" .b)
  binary="$work/$name"
  if ! $jbcc --exe "$source" -o "$binary" 2>"$work/$name.err"; then
    echo "FAIL $name: does not compile"
    sed 's/^/  /' "$work/$name.err"
    failed=1
    continue
  fi
  if [ -f "$examples/$name.stdout" ]; then
    if ! with_timeout 10 "$binary" </dev/null >"$work/$name.out" 2>&1; then
      echo "FAIL $name: exit status $?"
      failed=1
    elif ! cmp -s "$work/$name.out" "$examples/$name.stdout"; then
      echo "FAIL $name: output differs from $name.stdout"
      diff "$examples/$name.stdout" "$work/$name.out" | head -20 | sed 's/^/  /'
      failed=1
    else
      echo "ok   $name"
    fi
  else
    if printf q | with_timeout 10 "$binary" >/dev/null 2>&1; then
      echo "ok   $name (interactive, quits on q)"
    else
      echo "FAIL $name: exit status $? after q on stdin"
      failed=1
    fi
  fi
done

exit $failed
