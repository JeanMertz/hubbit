#!/bin/sh
set -e

if [ -d /etc/secrets ]; then
  for secret in /etc/secrets/*; do
    content=$(cat $secret)
    envName=$(basename $secret | awk '{ gsub("-", "_", $0); print toupper($0) }')
    eval "export $envName=$content"
  done
fi

exec bundle exec "$@"
