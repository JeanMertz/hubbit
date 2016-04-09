#!/bin/sh
set -e

gem install whenever

cron
whenever -w -f config/schedule.rb
touch /var/log/cron.log
tail -f /var/log/cron.log
