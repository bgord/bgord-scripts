#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_workflows_set_up

step_start "Check CI"
zizmor --pedantic .github/
step_end "Check CI"
