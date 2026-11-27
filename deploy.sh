#!/usr/bin/env bash
# Pushes main to jointtamp/jointtamp.github.io as jointtamp-deploy[bot], so no personal account appears publicly.
# Never push with `git push origin` (that uses your own SSH key and shows your account in the Actions/Deployments).
set -euo pipefail
cd "$(dirname "$0")"
[ "$(git config user.name)" = "Anonymous" ] || { echo "repo-local git user is not Anonymous" >&2; exit 1; }
if git log --format='%an %ae %cn %ce' | grep -vq '^Anonymous anonymous@users.noreply.github.com Anonymous anonymous@users.noreply.github.com$'; then
  echo "history contains non-anonymous commits" >&2; exit 1
fi
T=$(./app_token.sh)
git -c credential.helper= push "https://x-access-token:${T}@github.com/jointtamp/jointtamp.github.io.git" main "$@"
