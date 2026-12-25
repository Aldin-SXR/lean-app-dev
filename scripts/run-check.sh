#!/usr/bin/env bash
# Run a command, save its full output to a log, print only the end of it,
# and exit with the command's own exit code.
#
# Usage: run-check.sh [-n LINES] COMMAND [ARGS...]
#   -n LINES  lines to print when the command fails (default 60)

set -u

lines=60
if [ "${1:-}" = "-n" ]; then
  lines="${2:-}"
  case "$lines" in
    ''|*[!0-9]*) echo "run-check: -n needs a whole number" >&2; exit 64 ;;
  esac
  shift 2
fi

if [ "$#" -eq 0 ]; then
  echo "Usage: run-check.sh [-n LINES] COMMAND [ARGS...]" >&2
  exit 64
fi

log="$(mktemp "${TMPDIR:-/tmp}/run-check.XXXXXX")" || exit 70

"$@" >"$log" 2>&1
code=$?

total="$(wc -l <"$log" | tr -d ' ')"
if [ "$code" -eq 0 ]; then
  show=8
  echo "PASS (exit 0): $*"
else
  show="$lines"
  echo "FAIL (exit $code): $*"
fi

# Long single lines (minified code, data dumps) are cut as well.
tail -n "$show" "$log" | cut -c1-400
echo "[full output: $total lines in $log]"

exit "$code"
