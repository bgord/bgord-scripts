#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_e2e_set_up

set_node_timezone_to_utc
playwright_install

step_start "E2E open"
bunx --bun playwright test --config infra/e2e/playwright.config.ts --reporter null --ui --pass-with-no-tests
step_end "E2E open"
