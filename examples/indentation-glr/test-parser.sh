#!/usr/bin/env bash

# Generate, compile, and run one of the GLR indentation parser examples.
#
# Usage:
#   ./test-parser.sh Example1 'aab'
#   ./test-parser.sh DanglingElse < input.txt

set -euo pipefail

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "usage: $0 PARSER[.y] [INPUT]" >&2
    exit 2
fi

parser_name=${1##*/}
parser_name=${parser_name%.y}
grammar="$script_dir/$parser_name.y"

if [[ ! -f "$grammar" ]]; then
    echo "error: no GLR indentation example named '$parser_name'" >&2
    exit 1
fi

if [[ -n "${HAPPY:-}" ]]; then
    read -r -a happy_cmd <<< "$HAPPY"
else
    happy_cmd=(cabal exec happy --)
fi
ghc_cmd=${GHC:-ghc}
work_dir=$(mktemp -d "${TMPDIR:-/tmp}/happy-indentation-glr-XXXXXX")
trap 'rm -rf "$work_dir"' EXIT

"${happy_cmd[@]}" -g -l -i"$work_dir/$parser_name.info" \
    -o "$work_dir/Parser.hs" "$grammar"
cp "$script_dir/Runner.hs" "$work_dir/Runner.hs"
"$ghc_cmd" -v0 -O0 -i"$work_dir" -o "$work_dir/parser" "$work_dir/Runner.hs"

cat "$work_dir/$parser_name.info"

if [[ $# -eq 2 ]]; then
    printf '%s\n' "$2" | "$work_dir/parser"
else
    "$work_dir/parser"
fi
