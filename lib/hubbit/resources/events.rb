# frozen_string_literal: true

require 'rack/utils'
require 'openssl'
require 'securerandom'
require 'webmachine'
require 'webmachine/adapters/rack'
require 'hubbit/action_job'

# :no-doc:
module Hubbit
  # EventsResource
  #
  # WebMachine resource to handle events
  #
  class EventsResource < Webmachine::Resource
    def allowed_methods
      %w[HEAD POST]
    end

    def content_types_provided
      [['application/json', :to_json]]
    end

    def to_json
      200
    end

    def process_post
      Hubbit.actions.each_key do |name|
        ActionJob.perform_async(name, source)
      end

      true
    end

    def handle_exception(exception)
      ref = SecureRandom.hex(3)
      Hubbit.logger.error("[#{ref}] Exception occurred: #{exception}")
      e.backtrace.each { |line| Hubbit.logger.error("[#{ref}] #{line}") }
    end

    private

    def source
      source_class.new(
        event: event_name,
        request_context: {
          body: request.body.to_s,
          uri: request.uri
        }
      )
    end
  end
end

require 'hubbit/resources/container_events'
require 'hubbit/resources/cron_events'
require 'hubbit/resources/generic_events'
require 'hubbit/resources/github_events'
require 'hubbit/resources/rubygems_events'
require 'hubbit/resources/trello_events'
