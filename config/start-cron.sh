#!/bin/sh
set -e

apt-get update -yqq
apt-get install -yqq cron
gem install whenever

cron
whenever -w -f config/schedule.rb
touch /var/log/cron.log
tail -f /var/log/cron.log
