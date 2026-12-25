#!/usr/bin/env bash
# Check a repository against the baseline (see checklist.md).
# Usage: check-baseline.sh [--org-defaults] [--strict] [DIR]
#   --org-defaults  files the organisation provides as defaults (GitHub .github
#                   repository) count as present when missing in the repo
#   --strict        warnings also fail the run
# Exit: 0 ok, 1 required file missing or placeholder left, 2 usage error.
set -u
org_defaults=0; strict=0; dir=.
while [ $# -gt 0 ]; do
  case "$1" in
    --org-defaults) org_defaults=1 ;;
    --strict) strict=1 ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) dir="$1" ;;
  esac
  shift
done
[ -d "$dir" ] || { echo "not a directory: $dir" >&2; exit 2; }
cd "$dir" || exit 2

errors=0; warns=0
fail() { echo "FAIL  $1"; errors=$((errors+1)); }
warn() { echo "WARN  $1"; warns=$((warns+1)); }
ok()   { echo "ok    $1"; }

# have <label> <path>... : true if any path (or glob) exists
have() { local p; shift; for p in "$@"; do compgen -G "$p" >/dev/null && return 0; done; return 1; }

# need <level> <label> <inheritable 0|1> <path>...
need() {
  local level="$1" label="$2" inh="$3"; shift 3
  if have "$label" "$@"; then ok "$label"
  elif [ "$inh" = 1 ] && [ "$org_defaults" = 1 ]; then ok "$label (organisation default)"
  elif [ "$level" = req ]; then fail "$label missing (looked for: $*)"
  else warn "$label missing (looked for: $*)"
  fi
}

need req  "README"             0 README.md README.rst README.txt README
need req  "LICENSE"            0 LICENSE LICENSE.md LICENSE.txt COPYING LICENSES/*
need req  "SECURITY policy"    1 SECURITY.md .github/SECURITY.md docs/SECURITY.md
need req  "CODE_OF_CONDUCT"    1 CODE_OF_CONDUCT.md .github/CODE_OF_CONDUCT.md docs/CODE_OF_CONDUCT.md
need req  "CONTRIBUTING"       1 CONTRIBUTING.md .github/CONTRIBUTING.md docs/CONTRIBUTING.md
need warn "SUPPORT"            1 SUPPORT.md .github/SUPPORT.md docs/SUPPORT.md
need warn "issue templates"    1 .github/ISSUE_TEMPLATE/* .forgejo/ISSUE_TEMPLATE/* .gitea/ISSUE_TEMPLATE/* .github/ISSUE_TEMPLATE.md
need warn "pull request template" 1 .github/pull_request_template.md .github/PULL_REQUEST_TEMPLATE.md .forgejo/pull_request_template.md pull_request_template.md
need warn "FUNDING.yml"        1 .github/FUNDING.yml
need warn "CODEOWNERS"         0 CODEOWNERS .github/CODEOWNERS docs/CODEOWNERS .forgejo/CODEOWNERS
need warn ".editorconfig"      0 .editorconfig
need warn ".gitattributes"     0 .gitattributes
need warn "dependency updates (Dependabot or Renovate)" 0 .github/dependabot.yml .github/dependabot.yaml renovate.json renovate.json5 .renovaterc* .github/renovate.json .forgejo/renovate.json
need warn "OpenSSF Scorecard workflow" 0 .github/workflows/*scorecard* .forgejo/workflows/*scorecard*
need warn "release notes config" 0 .github/release.yml

# Security contact: SECURITY.md (own or inherited) names a private channel
sec=$(ls SECURITY.md .github/SECURITY.md docs/SECURITY.md 2>/dev/null | head -1)
if [ -n "$sec" ]; then
  if grep -Eqi 'security/advisories|private vulnerability|@[a-z0-9.-]+\.[a-z]{2,}' "$sec"; then ok "SECURITY.md names a private reporting channel"
  else fail "$sec names no private reporting channel (advisory form or e-mail)"; fi
fi

# Pages site: security.txt (RFC 9116) and Jekyll include
pages=0
{ [ -f CNAME ] || [ -f docs/CNAME ] || [ -f .nojekyll ] || [ -f _config.yml ] || [ -f docs/_config.yml ]; } && pages=1
if [ "$pages" = 1 ]; then
  if have x .well-known/security.txt docs/.well-known/security.txt static/.well-known/security.txt public/.well-known/security.txt; then
    ok "security.txt (Pages site)"
    f=$(ls .well-known/security.txt docs/.well-known/security.txt static/.well-known/security.txt public/.well-known/security.txt 2>/dev/null | head -1)
    grep -q '^Contact:' "$f" || fail "$f has no Contact field"
    grep -q '^Expires:' "$f" || fail "$f has no Expires field"
    exp=$(sed -n 's/^Expires: *//p' "$f" | head -1)
    if [ -n "$exp" ]; then
      now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
      [ "$exp" \> "$now" ] || fail "$f is expired ($exp)"
    fi
  else warn "security.txt missing for the Pages site (.well-known/security.txt)"; fi
  if [ -d .well-known ] || [ -d docs/.well-known ] || [ -d static/.well-known ] || [ -d public/.well-known ]; then
    for w in .github/workflows/*.yml .github/workflows/*.yaml; do
      [ -f "$w" ] && grep -q 'upload-pages-artifact' "$w" && ! grep -q 'include-hidden-files: *true' "$w" && \
        warn "$w uses upload-pages-artifact without include-hidden-files: true (.well-known is skipped, security.txt returns 404)"
    done
  fi
  for c in _config.yml docs/_config.yml; do
    [ -f "$c" ] && ! grep -q 'well-known' "$c" && warn "$c does not include .well-known (Jekyll skips dot folders: include: [\".well-known\"])"
  done
fi

# Left-over template placeholders. Only the names the baseline templates use
# count; other {{TOKENS}} (mock servers, template engines) are legitimate.
names='ORG|REPO|OWNER_HANDLE|YEAR|SPONSORS_ACCOUNT|OPEN_COLLECTIVE|LIBERAPAY|FUNDING_URL|SECURITY_EMAIL|CONDUCT_EMAIL|AI_INSTRUCTIONS_TAG|AI_INSTRUCTIONS_URL'
left=$(grep -rIlE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=.ai-instructions --exclude='check-baseline.sh' "\{\{($names)\}\}" . 2>/dev/null | head -5)
[ -z "$left" ] || fail "unreplaced {{PLACEHOLDER}} in: $(echo $left)"

echo "--- $errors failure(s), $warns warning(s)"
[ "$errors" -eq 0 ] || exit 1
[ "$strict" = 1 ] && [ "$warns" -gt 0 ] && exit 1
exit 0
