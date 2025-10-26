#!/usr/bin/env bash

set -e

echo "Applying permissions for /usr/share/nginx/html..."

find /usr/share/nginx/html/ \( -type f -execdir chmod 644 {} \; \) -o \( -type d -execdir chmod 711 {} \; \)
chown -R www-data:www-data /usr/share/nginx/html/

echo "Permissions applied."
