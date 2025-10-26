#!/usr/bin/env bash

set -euo pipefail

readonly URL="https://wordpress.org/latest.tar.gz"
readonly ARCHIVE_NAME="latest.tar.gz"
readonly TARGET_DIR="wordpress"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
WWW="$(cd "${SCRIPT_DIR}" && cd ../www && pwd)"

function asset() {
  local -a required_deps=()

  if ! (command -v wget &> /dev/null || command -v curl &> /dev/null); then
    required_deps+=("wget|curl")
  fi

  if ! command -v tar &> /dev/null; then
    required_deps+=("tar")
  fi

  if ! command -v sed &> /dev/null; then
    required_deps+=("sed")
  fi

  if [[ ${#required_deps[@]} -gt 0 ]]; then
    local deps_string

    printf -v deps_string '%s, ' "${required_deps[@]}"
    deps_string="${deps_string%, }"

    echo "Dependencies mistake. Install the following dependencies before proceeding: ${deps_string}" >&2
    return 1
  fi

  return 0
}

function request() {
  wget "$1" || curl -OL "$1"

  return $?
}

function extract() {
  local archive_name=$1

  tar -xzf "$archive_name"

  return $?
}

function wp_config_setup() {
  local wp_config="$1"
  local sed_inplace_arg

  if [[ "$(uname)" == "Darwin" ]]; then
    sed_inplace_arg="-i ''"
  else
    sed_inplace_arg="-i"
  fi

  sed "$sed_inplace_arg" 's/database_name_here/wordpress/g' "$wp_config"
  sed "$sed_inplace_arg" 's/username_here/root/g' "$wp_config"
  sed "$sed_inplace_arg" 's/password_here//g' "$wp_config"
  sed "$sed_inplace_arg" 's/localhost/mysql/g' "$wp_config"

  return $?
}

function wp_config_rename() {
  local wp_config_sample=$1
  local target_dir final_config_path

  target_dir=$(dirname "$wp_config_sample")
  final_config_path="${target_dir}/wp-config.php"

  if [[ -f "$wp_config_sample" ]]; then
    mv -f "$wp_config_sample" "$final_config_path"
  fi

  return $?
}

function wp_config_verified() {
  local config_file="$1"

  if [[ ! -f "$config_file" ]]; then
    return 1
  fi

  local -a placeholders=(
    "database_name_here"
    "username_here"
    "password_here"
    "localhost"
  )

  for placeholder in "${placeholders[@]}"; do
    if grep -q -F "$placeholder" "$config_file"; then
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
  echo "WordPress CMS has been installed"

  if [[ -f "$ARCHIVE_NAME" ]]; then
    rm "$ARCHIVE_NAME"
  fi
}

function main() {
  local debug_mode="$1"

  trap 'catch' ERR
  trap 'finally' EXIT

  if [[ "$debug_mode" == "--debug" ]]; then
    trap 'try' DEBUG
    shift
  fi

  if ! asset; then
    exit 1
  fi

  cd "$WWW" && {
    local wordpress_dir="${WWW}/${TARGET_DIR}"
    local wp_config="${wordpress_dir}/wp-config.php"
    local wp_config_sample="${wordpress_dir}/wp-config-sample.php"

    if [[ -d "$wordpress_dir" ]] && wp_config_verified "$wp_config"; then
      echo "WordPress already installed."
      exit 0
    fi

    echo "Download wordpress from ${URL}..." && request "$URL"
    echo "Extract archive to ${ARCHIVE_NAME}..." && extract "$ARCHIVE_NAME"

    echo "Rename ${wp_config_sample} to ${wp_config}..." && wp_config_rename "$wp_config_sample"
    echo "Sut up ${wp_config}..." && wp_config_setup "$wp_config"

    exit 0
  }
}

main "${1:-}"
