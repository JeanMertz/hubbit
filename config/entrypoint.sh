#!/bin/sh
set -e

if [ -d /etc/secrets ]; then
  for secret in /etc/secrets/*; do
    content=$(cat $secret)
    envName=$(basename $secret | awk '{ gsub("-", "_", $0); print toupper($0) }')
    eval "export $envName=$content"
  done
fi

if [ "$1" = "puma" ]; then
  remote_syslog
  touch /var/log/{hubbit,remote_syslog}.log

  remote_syslog --debug-log-cfg=/var/log/remote_syslog.log \
                --dest-host=logs3.papertrailapp.com \
                --dest-port=42405 \
                --hostname=hubbit.kubernetes \
                --tls=true \
                /var/log/hubbit.log

  exec stdbuf -o0 bundle exec "$@" 2>&1 | tee /var/log/hubbit.log
else
  exec bundle exec "$@"
fi
