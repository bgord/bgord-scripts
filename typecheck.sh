#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

step_start "Typecheck"
bun check --project tsconfig.json
step_end "Typecheck"
