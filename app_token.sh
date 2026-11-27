#!/usr/bin/env bash
# Prints a 1-hour installation token for the jointtamp-deploy GitHub App (actor: jointtamp-deploy[bot]).
set -euo pipefail
APP_ID=5949704
KEY=${JOINTTAMP_KEY:-$HOME/.ssh/jointtamp-deploy.pem}
ORG=jointtamp

b64() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
now=$(date +%s)
header=$(printf '{"alg":"RS256","typ":"JWT"}' | b64)
payload=$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' $((now - 60)) $((now + 540)) "$APP_ID" | b64)
sig=$(printf '%s.%s' "$header" "$payload" | openssl dgst -sha256 -sign "$KEY" | b64)
jwt="$header.$payload.$sig"

api() { curl -fsS -H "Authorization: Bearer $jwt" -H "Accept: application/vnd.github+json" "$@"; }
inst=$(api "https://api.github.com/orgs/$ORG/installation" | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')
api -X POST "https://api.github.com/app/installations/$inst/access_tokens" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["token"])'
