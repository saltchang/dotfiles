#!/bin/bash
# Pushes to a local bare repo from a clone made with git-template/. Needs gitleaks.
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp/home" GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME"
unset GIT_CONFIG_GLOBAL XDG_CONFIG_HOME

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

(cd "$repo_root" && ./scripts/setup-git-hooks.sh >/dev/null)
git config --global user.name test
git config --global user.email test@example.com
git init -q --bare "$tmp/remote.git"
git clone -q "$tmp/remote.git" "$tmp/clone" 2>/dev/null
cd "$tmp/clone"
[ -x .git/hooks/pre-push ] || fail "the clone has no pre-push hook"

commit() {
    printf '%s\n' "$2" >"$1"
    git add "$1"
    git commit -qm "$1"
}

commit clean hello
git push -q origin HEAD:refs/heads/main || fail "a clean push was blocked"

# Built at run time, so that this file holds no token.
token="ghp_$(printf 'aB3dE5fG7hJ9kL1mN2pQ4rS6tU8vW0xY%s' zC5b)"
commit secret "token = \"$token\""
if git push -q origin HEAD:refs/heads/leak 2>"$tmp/err"; then fail "a secret was pushed"; fi
grep -q "RuleID" "$tmp/err" || fail "the report names no rule"
if grep -q "$token" "$tmp/err"; then fail "the report shows the secret"; fi

git reset -q --hard HEAD~1
git push -q origin HEAD:refs/heads/other
git push -q origin :refs/heads/other || fail "deleting a remote branch was blocked"

commit later hello
if PATH=/nonexistent /bin/sh .git/hooks/pre-push </dev/null 2>/dev/null; then fail "a push without gitleaks was let through"; fi

mkdir "$tmp/bin"
printf '%s\n' '#!/bin/sh' 'echo "1:00PM ERR git log failed" >&2' >"$tmp/bin/gitleaks"
chmod +x "$tmp/bin/gitleaks"
if PATH="$tmp/bin:$PATH" git push -q origin HEAD:refs/heads/main 2>/dev/null; then fail "a scan that failed was let through"; fi

echo "ok"
