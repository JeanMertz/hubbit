# frozen_string_literal: true

# Send a notification to #inteam channel on Slack when a container event occurs

def trigger_if_event
  %w[container.create
     container.start
     container.restart
     container.stop
     container.oom
     container.destroy]
end

def action
  slack.ping(message, channel: '#inteam')
end

private

def message
  %(Container event "#{source.event_name}" just triggered on "#{payload['from']}")
end
