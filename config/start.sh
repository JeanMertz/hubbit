#!/bin/sh
set -e

if [ -d /etc/secrets ]; then
  for secret in /etc/secrets/*; do
    content=$(cat $secret)
    envName=$(basename $secret | awk '{ gsub("-", "_", $0); print toupper($0) }')
    eval "export $envName=$content"
  done
fi

remote_syslog

if [ "$1" = "puma" ]; then
  touch /var/log/hubbit.log

  remote_syslog --dest-host=logs3.papertrailapp.com \
                --dest-port=42405 \
                --hostname=hubbit.kubernetes \
                --tls=true \
                /var/log/hubbit.log

  exec bundle exec "$@" 2>&1 | tee /var/log/hubbit.log
else
  exec bundle exec "$@"
fi
