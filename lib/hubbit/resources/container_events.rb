# frozen_string_literal: true

require 'hubbit/sources/container'

module Hubbit
  # ContainerEventsResource
  #
  # WebMachine resource to handle Container events
  #
  class ContainerEventsResource < EventsResource
    def is_authorized?(header) # rubocop:disable Naming/PredicateName
      header.to_s.strip == 'supersecret'
    end

    private

    def event_name
      request.headers['X-Container-Event']
    end

    def source_class
      Source::Container
    end
  end
end
