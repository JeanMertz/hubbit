# frozen_string_literal: true

set :output, '/var/log/cron.log'

job_type :event, '/usr/bin/curl -sXPOST -H "X-Cron-Event: :task" ' \
                 '-H "Authorization: supersecret" localhost/events/cron :output'

every :weekday, at: '08:00' do
  event 'weekday_0800'
end

every :day, at: '02:00' do
  event 'daily_0200'
end

every :hour do
  event 'hourly'
end
