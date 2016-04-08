# encoding: UTF-8
# frozen_string_literal: true

# This is an example action, using the `cron` source, to tell the weather at 8
# in the morning.

require 'json'

def trigger_if_event
  'cron.weekday_0800'
end

def trigger_if_true
  !forecast.nil?
end

def action
  slack.ping(message, channel: '#developers', unfurl_links: false)
  slack.ping(xkcd_message, channel: '#developers') if xkcd_day?
end

private

def forecast
  @forecast ||= JSON.parse(Excon.get(forecast_url).body)
rescue Excon::Error
  nil
end

def forecast_url
  'https://api.forecast.io/forecast/8f727d7e6b41e8cd5c96f79ec49d48c7/' \
  "52.086587,5.102502,#{Time.now.to_i}?units=si"
end

def message
  <<-EOF
Good morning everyone,

it looks like the weather will be #{forecast['hourly']['summary'].downcase}
Enjoy your day with lots of _happy hackin'_!
EOF
end

def xkcd_message
  <<-EOF
By the way, today is XKCD day! Enjoy.

#{xkcd['img']}

#{xkcd['title']} — https://xkcd.com/#{xkcd['num']}
EOF
end

def xkcd_day?
  d = Date.today
  (d.monday? || d.wednesday? || d.friday?) && xkcd['day'].to_i == d.day
end

def xkcd
  @xkcd ||= JSON.parse(Excon.get('https://xkcd.com/info.0.json').body)
rescue Excon::Error
  {}
end
