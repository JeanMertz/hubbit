# frozen_string_literal: true
require 'sucker_punch'
require 'hubbit/action'

# :no-doc:
module Hubbit
  # ActionJob runs `Action`s concurrently using Celluloid Actors
  #
  class ActionJob
    include SuckerPunch::Job
    workers 4

    def perform(action, source)
      tag    = SecureRandom.hex(4)
      action = Hubbit.actions[action].new(name: action)
      source.helpers.each { |h| action = action.extend(h) }

      action.run!(source: source, tag: tag)
      log_action(tag, source, action)
    rescue => exception
      log_action(tag, source, action, exception)
    end

    private

    def log_action(tag, source, action, exception = nil)
      error(tag, "#{action.action_name} (#{source.location}):")
      error(tag, "event: #{source.event}")
      error(tag, "hubbit_config: #{action.hubbit_config}") if action.respond_to?(:hubbit_config)
      return unless exception

      error(tag, "Payload: #{source.payload}")
      error(tag, "Exception: #{exception}")
      exception.backtrace.each { |line| error(tag, line) }
    end

    def error(tag, message)
      Hubbit.logger.error("[#{tag}] #{message}")
    end
  end
end
