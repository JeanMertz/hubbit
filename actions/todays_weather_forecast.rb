# This is an example action, using the `cron` source, to tell the weather at 8
# in the morning.

def trigger_if_event
  'cron.weekday_0800'
end

def trigger_if_true
  !forecast.nil?
end

def action
  slack.ping message, channel: '#developers'
end

private

def forecast
  @forecast ||= (
    json = Excon.get(forecast_url)
    JSON.parse(json.body)
  )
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
