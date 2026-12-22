#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

set_node_timezone_to_utc
set_test_options

step_start "Test coverage"
bun test --coverage "${TEST_OPTIONS[@]}" tests/
step_end "Test coverage"
