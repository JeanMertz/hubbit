# frozen_string_literal: true
# Send a notification to #closed-issues channel on Slack when an issue is closed

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  payload['action'] == 'opened'
end

def action
  slack.ping message, channel: '#erik-test', icon_url: closed_icon_url
end

private

def message
  payload['pull_request']['html_url']
end

def closed_icon_url
  'https://cloud.githubusercontent.com/assets/1307291/10924224/' \
  '9d38e208-8285-11e5-80fd-6dfdb003709e.png'
end
