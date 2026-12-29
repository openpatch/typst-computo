#!/usr/bin/env bash
# Compiles the test documents and examples, checks that invalid input stops
# compilation with a clear message, and compiles all README examples.
# Usage: tests/run.sh [typst-binary]
set -euo pipefail
typst="${1:-typst}"
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

for f in tests/*.typ examples/*.typ; do
  case "$f" in tests/fehler-*) continue;; esac
  "$typst" compile --root . "$f" "$tmp/out.pdf" && echo "ok   $f"
done

expect_error() {  # name, Typst code, expected message part
  printf '#import "/src/lib.typ": *\n%s\n' "$2" > tests/fehler-tmp.typ
  if out=$("$typst" compile --root . tests/fehler-tmp.typ "$tmp/e.pdf" 2>&1); then
    echo "FAIL $1: compiled although it should not"; rm -f tests/fehler-tmp.typ; exit 1
  fi
  if ! grep -q -- "$3" <<<"$out"; then
    echo "FAIL $1: unexpected message"; echo "$out"; rm -f tests/fehler-tmp.typ; exit 1
  fi
  echo "ok   error: $1"
}
expect_error "too few digits" '#place-values(256, digits: 8)' "needs 9 digits"
expect_error "invalid base" '#place-values(5, base: 17)' "base must be between 2 and 16"
expect_error "negative number" '#place-values(-1)' "non-negative"
expect_error "unknown gate" '#cetz.canvas({ gate((0, 0), "maybe") })' "unknown gate"
expect_error "unknown graph node" '#graph-diagram((A: (0, 0)), (("A", "B"),))' "unknown node: B"
expect_error "unknown state" '#automaton(states: (q0: (0, 0)), transitions: (("q0", "q1", "a"),), start: "q0")' "unknown state: q1"
expect_error "unknown start state" '#automaton(states: (q0: (0, 0)), start: "q9")' "unknown start state: q9"
expect_error "structogram language" '#structogram("x = 1", lang: "fr")' "lang must be"
expect_error "structogram colours" '#structogram("x = 1", color-mode: "neon")' "color-mode must be"
rm -f tests/fehler-tmp.typ

python3 scripts/readme-images.py --typst "$typst" --check
echo "all tests passed"
