#!/usr/bin/env bash

set -euo pipefail

readonly TARGET_DIR="laravel"

LINUX_COMPOSER_INSTALL="/bin/bash -c \"$(curl -fsSL https://php.new/install/linux/8.4)\""
MAC_COMPOSER_INSTALL="/bin/bash -c \"$(curl -fsSL https://php.new/install/mac/8.4)\""
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
WWW="$(cd "${SCRIPT_DIR}" && cd ../www && pwd)"

function asset() {
    if ! command -v composer &> /dev/null; then
      echo "You don't have composer dependency. Install it and try again"
      echo "Linux: $LINUX_COMPOSER_INSTALL"
      echo "macOS: $MAC_COMPOSER_INSTALL"

      exit 1
    fi

    return 0
}

function laravel_env_setup() {
  local laravel_env="$1"
  local sed_inplace_arg

  if [[ "$(uname)" == "Darwin" ]]; then
    sed_inplace_arg="-i ''"
  else
    sed_inplace_arg="-i"
  fi

  sed "$sed_inplace_arg" 's/DB_HOST=127.0.0.1/DB_HOST=mysql/g' "$laravel_env"

  return $?
}

function laravel_env_verified() {
  local env_file="$1"

  if [[ ! -f "$env_file" ]]; then
    return 1
  fi

  local -a placeholders=(
    "DB_HOST=127.0.0.1"
  )

  for placeholder in "${placeholders[@]}"; do
    if grep -q -F "$placeholder" "$env_file"; then
      return 1
    fi
  done

  return 0
}

function try() {
  echo "Executing ${BASH_COMMAND}..."
}

function catch() {
  echo "An error was occurred in line: ${LINENO}. Status code: $?"
}

function finally() {
  echo "Laravel has been installed"
}

function main() {
  local php_version debug_mode

  if [[ "$1" == "--debug" ]]; then
    debug_mode="$1"
    php_version="$2"
  else
    php_version="$1"
    debug_mode="$2"
  fi

  trap 'catch' ERR
  trap 'finally' EXIT

  if [[ "$debug_mode" == "--debug" ]]; then
    trap 'try' DEBUG
    shift
  fi

  cd "$WWW" && {
    local laravel_env="${WWW}/${TARGET_DIR}/${php_version}/.env"

    if [[ -d "$TARGET_DIR/${php_version}" ]] && laravel_env_verified "$laravel_env"; then
      echo "Laravel already installed"

      exit 0
    fi

    echo "Install laravel application using create-project..." && \
      composer create-project --prefer-dist laravel/laravel "$TARGET_DIR" --quiet

    echo "Set up laravel env file..." && laravel_env_setup "$laravel_env"

    exit 0
  }
}

main "${1:-}" "${2:-}"
