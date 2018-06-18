# frozen_string_literal: true

require 'yaml'

module Hubbit
  module Source
    # Trello
    #
    # This class represents the Trello source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class Trello < Base
      def name
        'trello'
      end

      def location
        type = payload.dig('action', 'data', 'card') ? 'card' : 'board'

        "https://trello.com/#{type[0]}/#{payload.dig('action', 'data', type, 'shortLink')}"
      end

      def self_event?
        payload.dig('action', 'idMemberCreator') == ENV['TRELLO_SELF_ID']
      end

      def helpers
        super.push(ActionHelpers)
      end

      # ActionHelpers
      #
      # helpers specific to Trello source events.
      #
      module ActionHelpers
        def board_id
          payload.dig('action', 'data', 'board', 'id')
        end

        def hubbit_config
          @hubbit_config ||= begin
            options = { idBoards: board_id, cards_limit: 1, modelTypes: 'cards' }
            return {} unless (card = trello::Action.search('.hubbit.yml', options)['cards'].first)

            YAML.safe_load(card.desc.lines.to_a[1..-2].to_a.join) || {}
          end
        end
      end
    end
  end
end
