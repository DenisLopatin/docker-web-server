#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
SERVER_DIR="$(dirname "$SCRIPT_DIR")"
START_MARKER="# DOCKER WEB SERVER"
declare -A HOST_ENTRIES=(
  ["wordpress"]="127.0.0.1"
#  ["laravel-7-4"]="127.0.0.1"
#  ["laravel-8-0"]="127.0.0.1"
#  ["laravel-8-1"]="127.0.0.1"
#  ["laravel-8-2"]="127.0.0.1"
#  ["laravel-8-3"]="127.0.0.1"
#  ["laravel-8-4"]="127.0.0.1"
  ["next"]="127.0.0.1"
)
[[ "$(uname)" == "Darwin" ]] && HOSTS_FILE="/private/etc/hosts" || HOSTS_FILE="/etc/hosts"
[[ "$(uname)" == "Darwin" ]] && SUDO_CMD="" || SUDO_CMD="sudo"
ALLOWED_PHP_VERSIONS=("7.4" "8.0" "8.1" "8.2" "8.3" "8.4")
NEXT_PID=""

function install_applications() {
  local php_version="$1"

  "${SCRIPT_DIR}"/config/next.sh &
  "${SCRIPT_DIR}"/config/wordpress.sh &

  # "${SCRIPT_DIR}"/config/laravel.sh "$php_version" &

  wait

  return $?
}

function add_hosts() {
  add_host "${START_MARKER}"

  for host in "${!HOST_ENTRIES[@]}"; do
    ip=${HOST_ENTRIES[$host]}
    entry="${ip} ${host}"
    add_host "${entry}"
  done

  return $?
}

function add_host() {
  local line="$1"

  if ! grep -q -F "${line}" "$HOSTS_FILE"; then
    echo "Adding line: ${line}"

    [[ -s "$HOSTS_FILE" && "$(tail -c 1 "$HOSTS_FILE")" != "" ]] && echo | $SUDO_CMD tee -a "$HOSTS_FILE" > /dev/null

    echo "${line}" | $SUDO_CMD tee -a "$HOSTS_FILE" > /dev/null
  fi

  return $?
}

function remove_hosts() {
  remove_host "${START_MARKER}"

  for host in "${!HOST_ENTRIES[@]}"; do
    ip=${HOST_ENTRIES[$host]}
    entry="${ip} ${host}"
    remove_host "${entry}"
  done

  return $?
}

function remove_host() {
  local line="$1"
  local escaped_line
  local sed_inplace_arg

  if [[ "$(uname)" == "Darwin" ]]; then
    sed_inplace_arg="-i ''"
  else
    sed_inplace_arg="-i"
  fi

  if [[ "$line" == \#* ]]; then
    escaped_line="$line"
  else
    escaped_line=$(sed -e 's/[]\/$*.^[]/\\&/g' <<< "$line")
  fi

  if grep -q -F "${line}" "$HOSTS_FILE"; then
    echo "Removing line: ${line}"

    $SUDO_CMD sed "$sed_inplace_arg" "/${escaped_line}/d" "$HOSTS_FILE"
  fi

  return $?
}

function create_sert() {
  cd "${SERVER_DIR}/server/config/nginx/certs"

  if [[ -f server.key && -f server.crt ]]; then
    echo "Certs already exists"

    cd "$SERVER_DIR"

    return 0
  fi

  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout server.key -out server.crt \
    -subj "/C=RU/ST=State/L=City/O=LocalDev/CN=localhost"

  cd "$SERVER_DIR"

  return $?
}

function run_docker_compose() {
  docker compose -f docker-compose.yml -f docker-compose-dev.yml --profile full up -d --build

  return $?
}

function down_docker_compose() {
  docker compose -f docker-compose.yml -f docker-compose-dev.yml --profile full down -v

  return $?
}

function verify_containers() {
  sleep 30

  if docker ps --format "{{.Status}}" | grep -q '(unhealthy)' &> /dev/null; then
    echo "ERROR: Found unhealthy containers. Stopping..." >&2

    docker compose --profile full down

    return 1
  fi

  echo "Success: All containers are ready to work"
  return 0
}

function verify_php_extensions() {
  local missing=()
  local required=(
    'bcmath' 'bz2' 'calendar' 'ctype' 'curl' 'dba' 'dom' 'enchant'
    'exif' 'gd' 'gettext' 'gmp' 'iconv' 'intl' 'mbstring' 'opcache'
    'pcntl' 'pdo' 'pdo_mysql' 'pdo_pgsql' 'pdo_sqlite' 'pgsql' 'phar'
    'posix' 'session' 'simplexml' 'soap' 'sockets' 'tidy'
    'xml' 'xmlwriter' 'xsl' 'zip' 'apcu' 'igbinary' 'memcached'
    'msgpack' 'redis' 'imagick' 'imap' 'amqp' 'ldap' 'uuid' 'yaml'
    'fileinfo' 'mysqli' 'filter' 'ftp' 'rdkafka' 'protobuf' 'ssh2' 'ds'
    'xdebug'
  )

  local extensions
  extensions="$(docker exec fpm php -m | tr '[:upper:]' '[:lower:]')"

  for extension in "${required[@]}"; do
    if ! grep -qw "$extension" <<< "$extensions" &> /dev/null; then
      missing+=("$extension")
    fi
  done

  if [[ "${#missing[@]}" -gt 0 ]]; then
    for miss in "${missing[@]}"; do
      echo "ERROR: Required PHP extension '$miss' is missing!" >&2
    done

    return 1
  fi

  echo "Success. All required PHP extensions are enabled"
  return 0
}

function next_js_start() {
  cd "${SERVER_DIR}/tests/www/next"

  npx next dev -p 8880 &> /dev/null &
  NEXT_PID=$!

  cd "$SERVER_DIR"

  return $?
}

function next_js_stop() {
  if kill "$NEXT_PID" &> /dev/null; then

   sleep 5

   if ps -p "$NEXT_PID" > /dev/null; then
      kill -9 "$NEXT_PID" &> /dev/null
   fi
  fi

  return $?
}

function remove_www() {
  rm -rf "${SERVER_DIR}/server/www/wordpress" \
    "${SERVER_DIR}/server/www/laravel" \
    "${SERVER_DIR}/server/www/next"

  return $?
}

function remove_nginx_configs() {
  rm -rf "${SERVER_DIR}/server/config/nginx/conf.d/wordpress.conf" \
    "${SERVER_DIR}/server/config/nginx/conf.d/laravel.conf" \
    "${SERVER_DIR}/server/config/nginx/conf.d/next.conf"

  return $?
}

function verify() {
  local php_version="$1"
  local is_down="$2"

  echo "Run docker compose up [PHP-${php_version}]..." && PHP_VERSION="${php_version}" run_docker_compose
  echo "Waiting for containers to stabilize..." && verify_containers || exit 1
  echo "Verify PHP extensions..." && verify_php_extensions || exit 1

  if [[ "$is_down" == "true" ]]; then
    echo "Run docker compose down [PHP-${php_version}]" && down_docker_compose
  fi

  return $?
}

function try() {
  echo "Executing ${BASH_COMMAND}..."
}

function catch() {
  local docker_logs

  docker_logs=$(docker compose logs --no-color 2>&1) || docker_logs="Couldn't get the Docker Compose logs"

  echo "$docker_logs"
  echo "Stop next.js application..." && next_js_stop
  echo "Stops containers..." && down_docker_compose
  echo "Remove hosts..." && remove_hosts
  echo "Remove www..." && remove_www
  echo "Remove nginx configs..." && remove_nginx_configs
  
  echo "An error was occurred in line: ${LINENO}. Status code: $?"
}

function finally() {
  echo "Stop next.js application..." && next_js_stop
  echo "Stops containers..." && down_docker_compose
  echo "Remove hosts..." && remove_hosts
  echo "Remove www..." && remove_www
  echo "Remove nginx configs..." && remove_nginx_configs

  echo "Script execution has been completed"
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

  if [[ -n "$php_version" ]]; then
    if ! printf '%s\n' "${ALLOWED_PHP_VERSIONS[@]}" | grep -q -w "$php_version"; then
      echo "PHP version $php_version is not allowed"

      exit 1
    fi
  fi

  trap 'catch' ERR
  trap 'finally' EXIT

  if [[ "$debug_mode" == "--debug" ]]; then
    trap 'try' DEBUG
    shift
  fi

  cd "$SERVER_DIR" && {
    echo "Installing applications..." && install_applications "$php_version"
    echo "Run next.js application..." && next_js_start
    echo "Updating ${HOSTS_FILE} file..." && add_hosts
    echo "Creating certs..." && create_sert

    if [[ -n "$php_version" ]]; then
      verify "$php_version" false
    else
      verify 7.4 true
      verify 8.0 true
      verify 8.1 true
      verify 8.2 true
      verify 8.3 true
      verify 8.4 false
    fi

   # echo "Start e2e tests..." && PHP_TEST_VERSION=$php_version npm run tests:e2e-ci

    exit 0
  }
}

main "${1:-}" "${2:-}"
