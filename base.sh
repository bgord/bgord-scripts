#!/usr/bin/env bash

function setup_base_config {
  # -e (exit immediately if a command fails)
  # -o pipefail (quit even if a command in a pipeline fails)
  set -eo pipefail

  SCRIPT_STARTED_AT="${SCRIPT_STARTED_AT:-$(date +%s)}"
  trap 'elapsed=$(( $(date +%s) - SCRIPT_STARTED_AT )); echo -e "⏲ Finished in ${elapsed}s${NC}\n"' EXIT
}

RED="\033[1;31m"
GREEN="\033[1;32m"
BLUE="\033[1;34m"
NC="\033[0m"

PROJECT_NAME=$(basename $(git rev-parse --show-toplevel 2>/dev/null) 2>/dev/null || echo "not-in-git")

CURRENT_TIME=$(date +%F-%H-%M-%S)
CURRENT_TIMESTAMP=$(date +%s)

BUN_FMT_IGNORE=(
  --ignore-pattern="**/.fallow/**"
  --ignore-pattern="fallow-viz.html"
  --ignore-pattern="**/static/**"
  --ignore-pattern="**/build/**"
  --ignore-pattern="**/dist/**"
  --ignore-pattern="**/output/**"
  --ignore-pattern="**/public/**"
  --ignore-pattern="**/tmp/**"
  --ignore-pattern="**/bgord-scripts/**"
  --ignore-pattern="**/reports/**"
  --ignore-pattern="*.md"
  --ignore-pattern="*.mdx"
  --ignore-pattern="*.html"
  --ignore-pattern="*.yml"
  --ignore-pattern="*.yaml"
  --ignore-pattern="*.toml"
)

function info {
  local MESSAGE=$1
  echo -e "$BLUE   [info]$NC   $MESSAGE"
}

function success {
  local MESSAGE=$1
  # shellcheck disable=SC1087
  echo -e "$GREEN[success]$NC   $MESSAGE"
}

function error {
  local MESSAGE=$1
  echo -e "$RED  [error]$NC   $MESSAGE"
}

function new_line {
  echo -e ""
}

horizontal_line() {
  local cols

  if [ -n "${COLUMNS:-}" ]; then
    cols="$COLUMNS"
  elif [ -n "${TERM:-}" ] && [ "${TERM}" != "dumb" ] && command -v tput >/dev/null 2>&1; then
    cols="$(tput cols 2>/dev/null || echo 80)"
  else
    cols=80
  fi

  printf '%*s\n' "$cols" '' | tr ' ' '-'
}

function check_if_file_exists {
  step_start "File exists $1"
  if ! test -f "$1"; then
    error "File doesn't exist: $1"
    exit 1
  fi
  step_end "File exists $1"
}

function check_if_directory_exists {
  step_start "Directory exists $1"
  if ! test -d "$1"; then
    error "Directory doesn't exist: $1"
    exit 1
  fi
  step_end "Directory exists $1"
}

function check_if_directory_does_not_exist {
  if test -d "$1"
  then
    error "$1 directory exists"
    exit 1
  else
    success "$1 directory doesn't exist"
  fi
}

function check_if_package_installed {
  PACKAGE=$1

  if test $(jq -r --arg pkg "$PACKAGE" '.devDependencies[$pkg]' package.json) == 'null'
  then
    error "$PACKAGE package not installed"
    exit 1
  fi
}

function validate_non_empty {
  local VARIABLE_NAME=$1
  local VARIABLE_VALUE=$2

  if test -z "$VARIABLE_VALUE"
  then
    error "Empty argument: $VARIABLE_NAME";
    exit 1
  else
    success "Correct argument: $VARIABLE_NAME";
  fi
}

function check_if_binary_exists {
  local BINARY_NAME=$1
  local DISPLAY_NAME="${2:-$1}"

  if test -x "$(command -v $BINARY_NAME)"
  then
    success "$DISPLAY_NAME is installed"
  else
    error "$DISPLAY_NAME is not installed"
    exit 1
  fi
}

function allow_to_skip_within_5s {
  info "You can skip within 5s"

  info "5..."
  sleep 1

  info "4..."
  sleep 1

  info "3..."
  sleep 1

  info "2..."
  sleep 1

  info "1..."
  sleep 1

  success "Proceeding..."
}

function check_if_linux_or_macos {
  local KERNEL_NAME=$(uname -s)

  if test $KERNEL_NAME == "Linux" || test $KERNEL_NAME == "Darwin"
  then
    success "Your host machine is either Linux or MacOS"
  else
    error "Unsupported operating system, Linux or MacOS required"
    exit 1
  fi
}

function press_enter_to_continue {
  read -r -s -p "Press enter to continue..."
  echo -e ""
}

function validate_pascal_case {
  local VALUE="$1"

  if expr "$VALUE" : '^[A-Z][a-z]\{1,\}\([A-Z][a-z]\{1,\}\)*$' >/dev/null; then
    success "Correct PascalCase: $VALUE"
  else
    error "Invalid PascalCase: $VALUE"
    exit 1
  fi
}

function pascal_case_to_kebab_case {
  local PASCAL_CASE_VALUE="$1"
  local KEBAB_CASE_VALUE=$(echo "$PASCAL_CASE_VALUE" | sed 's/\([a-z0-9]\)\([A-Z]\)/\1-\2/g' | tr '[:upper:]' '[:lower:]')

  echo "$KEBAB_CASE_VALUE"
}

function set_node_timezone_to_utc {
  info "Setting node timezone to UTC"
  export TZ=UTC
}

function uses_happy_dom {
  jq -e '.devDependencies["happy-dom"]' package.json >/dev/null
}

function set_test_options {
  TEST_OPTIONS=()

  if test -f "tests/_setup.ts"
  then
    TEST_OPTIONS+=(--preload ./tests/_setup.ts)
  fi

  if uses_happy_dom
  then
    TEST_OPTIONS+=(--environment=happy-dom)
  fi
}

function ensure_web_set_up {
  if ! test -f "web/entry-client.tsx"
  then
    info "Web part not set up"
    exit 0
  fi
}

function ensure_drizzle_set_up {
  if ! test -d "infra/drizzle"
  then
    info "Database not set up"
    exit 0
  fi
}

function public_artifacts_remove {
  step_start "Remove public artifacts"
  rm -f public/*.js
  rm -f public/*.js.map
  step_end "Remove public artifacts"
}

function bgord_design_copy {
  step_start "@bgord/design copy"
  cp node_modules/@bgord/design/dist/main.min.css public
  step_end "@bgord/design copy"
}

function dev_engines_check {
  runtime=$(jq -r '.devEngines.runtime.name // ""' package.json)
  pm=$(jq -r '.devEngines.packageManager.name // ""' package.json)

  if test "$runtime" != "bun" || test "$pm" != "bun"; then
    error "Invalid devEngines in package.json"
    exit 1
  fi
}

# --- STEPS ---

CURRENT_STEP_TITLE=""

step_start() {
  CURRENT_STEP_TITLE="${1:-Unnamed step}"
  SECONDS=0
  echo -e "${BLUE}▶ ${CURRENT_STEP_TITLE}${NC} • $(date '+%Y-%m-%d %H:%M:%S')"
}

step_end() {
  local given_title="${1:-$CURRENT_STEP_TITLE}"
  local elapsed="${SECONDS}"
  echo -e "${GREEN}✓ ${given_title} — ${elapsed}s${NC}"
  horizontal_line
  CURRENT_STEP_TITLE=""
}
