#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

step_start "Deps outdated"
outdated=$(bun outdated)
echo "$outdated"

if grep -q 'Package.*Current.*Update.*Latest' <<< "$outdated"; then
  error "There are outdated deps."
  exit 1
fi

success "All deps are up-to-date."
step_end "Deps outdated"
