# frozen_string_literal: true

# Manages webhooks on boards.
#
# Trello requires us to register a webhook for each "model" that exists
# (boards, users, etc...). Luckily, we have a global hook on the "Hubbit" user,
# which we can use to monitor when that user is added to a new board.
#
# If it is, we add a webhook to that board as well. If Hubbit is removed from
# the board, we remove the webhook.

def trigger_if_event
  %w(trello.add_member_to_board trello.remove_member_from_board)
end

def trigger_if_true
  should_add_webhook? || should_remove_webhook?
end

def action
  should_add_webhook? ? register_board_webhook : remove_board_webhook
end

private

def register_board_webhook
  Trello::Webhook.create(
    description: 'Hubbit',
    id_model: board_id,
    callback_url: source.request_uri.to_s
  )
end

def remove_board_webhook
  id = webhooks.first { |w| w['idModel'] == board_id }['id']
  trello::Webhook.find(id).delete
end

def should_add_webhook?
  hubbit_added? && !webhook_exists?
end

def should_remove_webhook?
  hubbit_removed? && webhook_exists?
end

def hubbit_added?
  payload.dig('action', 'data', 'idMemberAdded') == ENV['TRELLO_SELF_ID']
end

def hubbit_removed?
  payload.dig('action', 'data', 'idMember') == ENV['TRELLO_SELF_ID']
end

def webhook_exists?
  webhooks.any? { |w| w['idModel'] == board_id }
end

def webhooks
  @webhooks ||= trello::Token.find(ENV['TRELLO_MEMBER_TOKEN']).webhooks
end
