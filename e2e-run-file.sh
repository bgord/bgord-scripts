#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

FILE_TO_RUN=$1

validate_non_empty "FILE_TO_RUN" "$FILE_TO_RUN"
check_if_file_exists "$FILE_TO_RUN"

shift

set_node_timezone_to_utc
playwright_install

step_start "E2E run file"
bunx --bun playwright test --config infra/e2e/playwright.config.ts --reporter list "$FILE_TO_RUN" "$@"
step_end "E2E run file"
