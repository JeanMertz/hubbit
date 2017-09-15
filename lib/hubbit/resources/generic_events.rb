# frozen_string_literal: true

require 'hubbit/sources/generic'

module Hubbit
  # GenericEventsResource
  #
  # WebMachine resource to handle Generic events
  #
  class GenericEventsResource < EventsResource
    def is_authorized?(header) # rubocop:disable Naming/PredicateName
      header.to_s.strip == 'supersecret'
    end

    private

    def event_name
      request.headers['X-Event'] || 'event'
    end

    def source_class
      Source::Generic
    end
  end
end
