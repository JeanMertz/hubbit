# frozen_string_literal: true

# Pre-fill a new Trello card with templated variables.
#
# The following variables can be configured:
#
#   * description
#   * checklists + items
#
# The template is defined in the ".hubbit.yml" card, as follows:
#
#   ```yml
#   ---
#   new_card_template:
#     templates:
#       default:
#         description: |
#           **As a** ...
#           **I want to** ...
#           **So that** ...
#         checklists:
#         - title: AC
#           items:
#           - name: copy updated
#           - name: tests added
#           - name: tested on production
#         - title: PRs
#   ```

def trigger_if_event
  'trello.create_card'
end

def trigger_if_true
  template.present? && card.name[0] != '!'
end

def action
  card.desc = template['description']
  card.save
  add_checklists
end

private

def add_checklists
  template['checklists'].to_a.each do |attributes|
    checklist = JSON.parse(card.create_new_checklist(attributes['title']))
    next if attributes['items'].to_a.empty?

    checklist = trello::Checklist.find(checklist['id'])
    attributes['items'].each { |item| checklist.add_item(item['name']) }
  end
end

def template
  hubbit_config.dig('new_card_template', 'templates', 'default')
end

def card
  @card ||= trello::Card.find(payload.dig('action', 'data', 'card', 'id'))
end
