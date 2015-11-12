#!/bin/sh
set -e

cron
whenever -w -f /schedule.rb
touch /var/log/cron.log
tail -f /var/log/cron.log
