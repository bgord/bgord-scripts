#!/usr/bin/env bash

source bgord-scripts/base.sh
setup_base_config

info "Project: $PROJECT_NAME"

step_start "DB sync production to local"
rm -f sqlite.db-wal sqlite.db-shm
scp "production:/var/www/$PROJECT_NAME/sqlite.db*" .
step_end "DB sync production to local"
