# frozen_string_literal: true

# Send a message to Slack whenever the Brains hourly test package failed

def trigger_if_event
  'generic.brains-hourly-failed'
end

# DEPRECATED: this action is not used anymore, disabling before removing.
#
def trigger_if_true
  false
end

def action
  slack.ping('', attachments: [attachment], channel: '#inteam')
end

private

def attachment
  {
    fallback: title,
    title: title,
    text: output,
    color: '#ff6255',
    mrkdwn_in: %w[text]
  }
end

def title
  '<!channel>: Brains hourly test-package failed!'
end

def output
  "```#{payload['output']}```"
end
