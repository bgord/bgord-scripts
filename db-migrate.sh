#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_drizzle_set_up

step_start "DB migrate"
bun bgord-scripts/db-migrate.ts
step_end "DB migrate"
