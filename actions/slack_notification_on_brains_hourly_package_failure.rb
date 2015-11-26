# Send a message to Slack whenever the Brains hourly test package failed

def trigger_if_event
  'generic.brains-hourly-failed'
end

def action
  slack.ping('', attachments: [attachment], channel: '#inteam')
end

private

def attachment
  {
    fallback: title,
    pretext: 'Oh no, <!channel> something went terribly wrong!',
    color: '#ff6255',
    fields: [{ title: 'Log output', value: output, short: false }]
  }
end

def title
  'Brains hourly test-package failed'
end

def output
  "```#{payload['output']}```"
end
