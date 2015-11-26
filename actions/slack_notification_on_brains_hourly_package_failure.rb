# Send a message to Slack whenever the Brains hourly test package failed

def trigger_if_event
  'generic.brains-hourly-failed'
end

def action
  slack.ping title, attachments: [attachment], channel: '#inteam'
end

private

def attachment
  {
    fallback: title,
    title: title,
    text: output,
    color: 'danger'
  }
end

def title
  'The Brains hourly test-package failed'
end

def output
  payload['output']
end
