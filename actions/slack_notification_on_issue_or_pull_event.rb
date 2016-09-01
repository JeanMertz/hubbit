# frozen_string_literal: true

# slack_notification_on_issue_or_pull_event
#
# Send a notification to configured Slack channels when a PR is opened.
#
# To use this action, add the proper configuration to a repository, for Hubbit
# to know where to post the notification.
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
#   * `channels[].events` - Array of events (`opened` and/or `closed`).
#                          (default: opened)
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
#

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
  return true if channel['events'].to_a.empty? && payload['action'] == 'opened'

  channel['events'].include?(payload['action'])
end

def message
  "#{actor_name} just #{payload['action']} #{issue_or_pull} [#{issue_id}](#{url}): _#{title}_"
end

def actor_name
  @actor_name ||= begin
    user = gh.user(payload['sender']['login'])
    user.name || user.login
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

def config
  hubbit_config.fetch(action_name, {})
end
