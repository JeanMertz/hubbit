# frozen_string_literal: true

require 'hubbit/sources/trello'

module Hubbit
  # TrelloEventsResource
  #
  # WebMachine resource to handle Trello events
  #
  class TrelloEventsResource < EventsResource
    def is_authorized?(_header) # rubocop:disable Naming/PredicateName
      true # TODO: add validation
    end

    private

    def event_name
      JSON.parse(request.body.to_s)['action']['type'].underscore
    rescue JSON::ParserError
      'INVALID'
    end

    def source_class
      Source::Trello
    end
  end
end
