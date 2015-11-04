# Send a notification to #closed-issues channel on Slack when an issue is closed

def trigger_if_event
  'github.issues'
end

def trigger_if_true
  issue_closed?
end

def action
  slack.ping(message, channel: '#closed-issues', icon_url: closed_icon_url)
end

private

def issue_closed?
  payload['action'] == 'closed'
end

def message
  "#{actor_name} just closed issue [#{issue_id}]" \
  "(#{payload['issue']['html_url']}): _#{payload['issue']['title']}_"
end

def actor_name
  user = gh.user(payload['sender']['login'])
  user.name || user.login
end

def issue_id
  "#{payload['repository']['name']}##{payload['issue']['number']}"
end

def closed_icon_url
  'https://cloud.githubusercontent.com/assets/1307291/10924224/' \
  '9d38e208-8285-11e5-80fd-6dfdb003709e.png'
end
