#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_drizzle_set_up

step_start "SQLite driver install"
# Only the studio needs it, --no-save keeps it out of package.json and bun.lock
bun add --no-save better-sqlite3@13.2.0
step_end "SQLite driver install"

step_start "DB studio open"
bunx drizzle-kit studio --config bgord-scripts/templates/drizzle.config.ts
step_end "DB studio open"
