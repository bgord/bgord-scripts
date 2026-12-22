#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

step_start "Check code"
bun --config=bgord-scripts/templates/bun-lint.toml lint \
    --no-script \
    --no-error-on-unmatched-pattern \
    --fix \
    .
step_end "Check code"
