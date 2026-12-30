#!/bin/sh
# validate-specs.sh — SPECv1 structural validator (integrity dimension).
# Checks: 11 folders exist, primary file per folder carries the minimum
# schema headings, normative keyword present, and no lowercase
# must/should/may in normative text. Exit 1 on any failure.
set -eu

fail=0
check_file() {
  f="$1"
  if [ ! -f "$f" ]; then echo "MISSING: $f"; fail=1; return; fi
  for h in "## Scope" "## Normative Statements (RFC 2119)" "## Open Questions" "## Change Log"; do
    if ! grep -qF "$h" "$f"; then echo "MISSING HEADING '$h' in $f"; fail=1; fi
  done
  if ! grep -qE '\b(MUST|SHOULD|MAY)\b' "$f"; then echo "NO RFC2119 KEYWORD in $f"; fail=1; fi
  if grep -qE '\b(must|should|may)\b' "$f"; then
    echo "LOWERCASE normative word in $f:"
    grep -nE '\b(must|should|may)\b' "$f" | head -5
    fail=1
  fi
}

# README is the spec index, not a discipline folder: existence only.
if [ ! -f README.md ]; then echo "MISSING: README.md"; fail=1; fi
check_file 01-product-vision/product-vision.md
check_file 01-product-vision/org-structure.md
check_file 02-prd/prd.md
check_file 03-architecture/architecture.md
check_file 04-adrs/adrs.md
check_file 05-requirements/requirements.md
check_file 06-schemas/schemas.md
check_file 07-sdlc/sdlc.md
check_file 08-code-conventions/code-conventions.md
check_file 09-housekeeping/housekeeping.md
check_file 10-script-helpers/script-helpers.md
check_file 11-implementation-plan/implementation-plan.md

if [ "$fail" -ne 0 ]; then echo "SPEC VALIDATION FAILED"; exit 1; fi
echo "SPEC VALIDATION PASSED"
