#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)

fail() {
  printf '%s\n' "FAIL: $1" >&2
  exit 1
}

postgres_version=$(awk '
  /<groupId>org\.postgresql<\/groupId>/ { found=1; next }
  found && /<version>/ {
    if (match($0, /<version>[^<]+<\/version>/)) {
      version=substr($0, RSTART + 9, RLENGTH - 19)
      print version
      exit
    }
  }
' "$repo_root/backend/pom.xml")
[ "$postgres_version" = "42.7.11" ] || fail "PostgreSQL JDBC driver must be 42.7.11"

assert_non_root_user() {
  dockerfile=$1
  if ! grep -Eq '^[[:space:]]*USER[[:space:]]+[^[:space:]#]+' "$dockerfile"; then
    fail "$dockerfile must declare a non-root USER"
  fi
  if grep -Eq '^[[:space:]]*USER[[:space:]]+root([[:space:]#]|$)' "$dockerfile"; then
    fail "$dockerfile must not run as root"
  fi
}

assert_healthcheck() {
  dockerfile=$1
  grep -Eq '^[[:space:]]*HEALTHCHECK[[:space:]]+' "$dockerfile" || fail "$dockerfile must declare a HEALTHCHECK"
}

assert_non_root_user "$repo_root/backend/Dockerfile"
assert_non_root_user "$repo_root/infra/postgres/Dockerfile"
assert_healthcheck "$repo_root/backend/Dockerfile"
assert_healthcheck "$repo_root/frontend/Dockerfile"
assert_healthcheck "$repo_root/infra/postgres/Dockerfile"

grep -Fq 'http://localhost:8080/api/health' "$repo_root/backend/Dockerfile" || fail "backend healthcheck must use the existing health endpoint"
grep -Fq 'http://127.0.0.1/healthz' "$repo_root/frontend/Dockerfile" || fail "frontend healthcheck must use the existing health endpoint"
grep -Fq 'pg_isready' "$repo_root/infra/postgres/Dockerfile" || fail "PostgreSQL healthcheck must use pg_isready"

printf '%s\n' 'Dockerfile security requirements satisfied'
