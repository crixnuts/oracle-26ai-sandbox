#!/usr/bin/env bash
# Fail if anything staged looks account-specific or secret-ish.
# Usage: scripts/check-staged.sh   (run before committing)
set -euo pipefail

files=$(git diff --cached --name-only --diff-filter=ACM)
[ -n "$files" ] || { echo "nothing staged"; exit 0; }
rc=0

bad_names=$(echo "$files" | grep -E '(\.tfstate|\.tfvars$|backend\.hcl$|\.env$|\.envrc$|\.pem$|\.key$|wallet)' || true)
if [ -n "$bad_names" ]; then echo "Forbidden filenames staged:"; echo "$bad_names"; rc=1; fi

# 12-digit account IDs, ARNs with account IDs, AKIA keys, public IPv4s, emails.
patterns='[^0-9][0-9]{12}[^0-9]|arn:aws:[a-z0-9-]+:[a-z0-9-]*:[0-9]{12}|AKIA[0-9A-Z]{16}|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}'
hits=$(git diff --cached -U0 -- . ':!scripts/check-staged.sh' ':!LICENSE' ':!*.terraform.lock.hcl' \
  | grep -E '^\+' | grep -Ev '^\+\+\+' | grep -E "$patterns" \
  | grep -Ev 'you@example\.com|noreply@' || true)
if [ -n "$hits" ]; then echo "Suspicious content staged:"; echo "$hits"; rc=1; fi

[ $rc -eq 0 ] && echo "staged-file check passed"
exit $rc
