#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

set_node_timezone_to_utc
set_test_options

export NODE_ENV="test"

step_start "Test"
bun test "${TEST_OPTIONS[@]}" tests/ "$@"
step_end "Test"
