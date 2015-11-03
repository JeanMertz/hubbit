#!/bin/sh
set -e

whenever -w -f /schedule.rb
touch /var/log/cron.log
tail -f /var/log/cron.log
