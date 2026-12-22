#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

set_node_timezone_to_utc

export NODE_ENV="test"

if test -f "tests/_setup.ts"
then
  export BUN_OPTIONS="--config=bgord-scripts/templates/bunfig-test-setup.toml"
fi

if uses_happy_dom
then
  export BUN_OPTIONS="$BUN_OPTIONS --environment=happy-dom"
fi

step_start "Test mutation"
if test -f "tests/mutation-verdicts.json"
then
  bunx fallow mutation --all --allow-dirty --config bgord-scripts/templates/fallow-mutation.json --verdicts tests/mutation-verdicts.json "$@"
else
  bunx fallow mutation --all --allow-dirty --config bgord-scripts/templates/fallow-mutation.json "$@"
fi
step_end "Test mutation"
