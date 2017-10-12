# frozen_string_literal: true

# move_trello_cards_between_lists
#
# Uses Trello config + cron to move all cards in a specific list on Trello to
# another list.
#
# Can be used to have all cards in the "doing" list be moved to the
# "Current Sprint" list at night, so everyone starts "fresh" in the morning.
#
# The Hubbit configuration is as follows:
#
#   trello:
#     move_trello_cards_between_lists:
#       from: Doing
#       to: Current Sprint
#
# When no configuration is found, the action is skipped.

def trigger_if_event
  'cron.daily_0200'
end

def trigger_if_true
  unprocessed_lists.any?
end

def action
  unprocessed_lists.each do |from_to_lists|
    from, to = from_to_lists
    from.move_all_cards(to)
  end
end

private

def unprocessed_lists
  @unprocessed_lists ||= begin
    query = { cards_limit: 100, modelTypes: 'cards', card_fields: 'desc,idBoard' }
    cards = trello::Action.search('.hubbit.yml', query)['cards']

    cards.map do |card|
      next unless (config = YAML.safe_load(card.desc.lines.to_a[1..-2].to_a.join))
      next unless (config = config.dig('trello', 'move_trello_cards_between_lists'))
      next unless config['from'] && config['to']

      from_to_lists(card, config)
    end.compact
  end
end

def from_to_lists(card, config)
  lists = card.board.lists
  from  = lists.find { |list| config['from'] == list.name }
  to    = lists.find { |list| config['to'] == list.name }
  return unless from && to

  [from, to]
end
