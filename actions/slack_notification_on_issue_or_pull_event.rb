# frozen_string_literal: true

# slack_notification_on_issue_or_pull_event
#
# Send a notification to configured Slack channels when an event is triggered.
#
# To use this action, add the proper configuration to a repository, for Hubbit
# to know on which event to act, and where to post the notification.
#
# Options:
#
#   * `channels` - array of channels to send notification to. Action is not
#                  triggered if this list is empty.
#                  (default: [])
#
#   * `channels[].name` - name of the channel to send notification to
#
#   * `channels[].types` - send a notification on `pull` or `issue` creation, or
#                          both.
#                          (default: both)
#
#   * `channels[].events` - Array of events (`opened`, `closed`, `labeled`).
#                          (default: opened)
#
#                           If an event has extra configuration options, this
#                           should be an array of hashes, with `name` for the
#                           event name, and any extra event-specific options
#                           like a `labels` array for the `labeled` event. See
#                           example below.
#
# Example:
#
# slack_notification_on_issue_or_pull_event:
#   channels:
#   - name: general
#     types:
#     - issue
#     events:
#     - closed
#   - name: overheard
#     types:
#     - pull
#   - name: developers
#   - name: android
#     types:
#     - issue
#     events:
#     - name: labeled
#       labels:
#       - critical

def trigger_if_event
  %w(github.pull_request github.issues)
end

def trigger_if_true
  channels_for_current_event.any?
end

def action
  channels_for_current_event.each { |channel| slack.ping(message, channel: "##{channel}") }
end

private

def channels_for_current_event
  channels
    .select { |channel| trigger_channel_on_current_type?(channel) }
    .select { |channel| trigger_channel_on_current_event?(channel) }
    .map { |channel| channel['name'] }
end

def trigger_channel_on_current_type?(channel)
  return true if channel['types'].to_a.empty?

  (channel['types'].include?('pull') && source.event == 'github.pull_request') ||
    (channel['types'].include?('issue') && source.event == 'github.issues')
end

def trigger_channel_on_current_event?(channel)
  return true if events(channel).empty? && payload['action'] == 'opened'

  events(channel).include?(payload['action']) && event_options_match?(channel)
end

def event_options_match?(channel)
  return true if event_options(channel).empty? || event_options(channel).keys == ['name']

  case payload['action']
  when 'labeled'
    event_options(channel).fetch('labels', {}).include?(payload['label']['name'])
  else
    true
  end
end

def message
  "#{escaped_actor_name} just #{action_message} #{issue_or_pull} [#{issue_id}](#{url}): _#{title}_"
end

def escaped_actor_name
  actor_name.split.compact.map { |n| n.insert(1, "\u200B") }.join(' ')
end

def actor_name
  @actor_name ||= begin
    user = gh.user(payload['sender']['login'])
    user.name || user.login
  end
end

def action_message
  case payload['action']
  when 'labeled'
    "added label \`#{payload['label']['name']}\` to"
  when 'closed'
    return 'merged' if payload.dig('pull_request', 'merged')

    payload['action']
  else
    payload['action']
  end
end

def issue_id
  "#{payload['repository']['name']}##{number}"
end

def issue_or_pull
  payload['issue'] ? 'issue' : 'pull request'
end

def title
  payload.dig('issue', 'title') || payload.dig('pull_request', 'title')
end

def number
  payload['number'] || payload['issue']['number']
end

def url
  payload.dig('issue', 'html_url') || payload.dig('pull_request', 'html_url')
end

def channels
  config.fetch('channels', [])
end

def events(channel)
  channel['events'].to_a.map { |e| e.respond_to?(:keys) ? e['name'] : e }
end

def event_options(channel)
  channel['events'].to_a.find { |e| e.respond_to?(:keys) && e['name'] == payload['action'] } || {}
end

def config
  hubbit_config.fetch(action_name, {})
end
