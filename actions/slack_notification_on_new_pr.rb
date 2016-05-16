# frozen_string_literal: true
# Send a notification to #closed-issues channel on Slack when an issue is closed

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  payload['action'] == 'opened'
end

def action
  response = Excon.get(
    pr.patch_url,
    user: @gh.login,
    password: @gh.access_token,
    headers: { 'Accept': 'application/vnd.github.3.patch' }
  )
  slack.ping response.body, channel: '#erik-test', icon_url: closed_icon_url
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
