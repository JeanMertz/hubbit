# frozen_string_literal: true
# Send a notification to #closed-issues channel on Slack when an issue is closed

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  payload['action'] == 'opened'
end

def action
  diff = gh.pull(repository_name, payload['number'], accept: 'application/vnd.github.v3.patch')
  slack.ping diff, channel: '#erik-test', icon_url: closed_icon_url
end

private

def pr
  @pr ||= gh.pull(repository_name, payload['pull_request']['html_url'][/\d$/])
end

def message
  payload['pull_request']['html_url']
end

def closed_icon_url
  'https://cloud.githubusercontent.com/assets/1307291/10924224/' \
  '9d38e208-8285-11e5-80fd-6dfdb003709e.png'
end
