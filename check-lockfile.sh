#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

check_if_file_exists "bun.lock"

step_start "Check lockfile"
bun bgord-scripts/check-lockfile.ts
step_end "Check lockfile"
