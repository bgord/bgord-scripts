#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_e2e_set_up

set_node_timezone_to_utc

step_start "E2E open"
export PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS=1
bunx --bun playwright install chromium
bunx --bun playwright test --config infra/e2e/playwright.config.ts --reporter null --ui --pass-with-no-tests
step_end "E2E open"
