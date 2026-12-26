#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

if test -f "scripts/server-start-test.sh"
then
  info "Server start test script exists"
  bash scripts/server-start-test.sh
  exit
else
  info "Server start test script does not exist"
fi

# ==========================================================

export NODE_ENV="staging"
export DATABASE_PATH="sqlite.e2e.db"

info "Environment: e2e (staging adapters, $DATABASE_PATH)"

ensure_drizzle_set_up

mkdir -p infra/adapters/system/tmp

./bgord-scripts/db-reset.sh

step_start "DB seed e2e"
bun --env-file=".env.$NODE_ENV" scripts/db-seed.ts
step_end "DB seed e2e"

./bgord-scripts/web-build-bun.sh

step_start "Server start e2e"
bun run \
  --env-file=".env.$NODE_ENV" \
  index.ts
step_end "Server start e2e"
