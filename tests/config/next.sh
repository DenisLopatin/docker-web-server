#!/usr/bin/env bash

set -euo pipefail

readonly TARGET_DIR="next"

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
WWW="$(cd "${SCRIPT_DIR}" && cd ../www && pwd)"
INSTALLER=""

function asset() {
  if ! command -v node &> /dev/null; then
    echo "Error: Node.js was not found. Please install Node.js." >&2
    return 1
  fi

  if command -v npm &> /dev/null; then
    INSTALLER="npx"
  elif command -v pnpm &> /dev/null; then
    INSTALLER="pnpm"
  elif command -v yarn &> /dev/null; then
    INSTALLER="yarn"
  elif command -v bun &> /dev/null; then
    INSTALLER="bun"
  else
    echo "Error: The package manager was not found: (npm, pnpm, yarn или bun)." >&2
    return 1
  fi

  echo "Package manager found: $INSTALLER"
  return 0
}

function next_js_install() {
  local target_dir="$1"

  if command -v npm &> /dev/null; then
    "$INSTALLER" create-next-app@latest "$target_dir" --yes
  else
    "$INSTALLER" create next-app@latest "$target_dir" --yes
  fi

  return $?
}

function try() {
  echo "Executing ${BASH_COMMAND}..."
}

function catch() {
  echo "An error was occurred in line: ${LINENO}. Status code: $?"
}

function finally() {
  echo "Next.js application has been installed"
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
    local next_js_dir="${WWW}/${TARGET_DIR}"

    if [[ -d "$TARGET_DIR" ]]; then
      echo "Next.js already installed"

      exit 0
    fi

    echo "Install Next.js..." && next_js_install "$next_js_dir"

    exit 0
  }
}

main "${1:-}"
