#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

set_node_timezone_to_utc

export NODE_ENV="test"

step_start "Test mutation"
bunx fallow mutation --all --allow-dirty --config bgord-scripts/templates/fallow-mutation.json "$@"
step_end "Test mutation"
