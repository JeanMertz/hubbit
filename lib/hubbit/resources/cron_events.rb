# frozen_string_literal: true

require 'hubbit/sources/cron'

module Hubbit
  # CronEventsResource
  #
  # WebMachine resource to handle Cron events
  #
  class CronEventsResource < EventsResource
    def is_authorized?(header) # rubocop:disable Naming/PredicateName
      header.to_s.strip == 'supersecret'
    end

    private

    def event_name
      request.headers['X-Cron-Event']
    end

    def source_class
      Source::Cron
    end
  end
end
