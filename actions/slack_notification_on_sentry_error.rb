# frozen_string_literal: true

# Send a message to Slack whenever a Sentry project triggers an error

def trigger_if_source
  'generic'
end

def action
  Hubbit.logger.send(:info, payload)
end
