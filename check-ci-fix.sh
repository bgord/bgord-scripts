#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

ensure_workflows_set_up

step_start "Check CI fix"
zizmor --pedantic --fix=all .github/ 
step_end "Check CI fix"
