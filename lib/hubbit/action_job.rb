require 'sucker_punch'
require 'hubbit/action'

# :no-doc:
module Hubbit
  # ActionJob runs `Action`s concurrently using Celluloid Actors
  #
  class ActionJob
    include SuckerPunch::Job
    workers 4

    attr_reader :event, :payload

    def perform(action, event, payload)
      tag    = SecureRandom.hex(4)
      action = Hubbit.actions[action].new(name: action)

      action.run!(event: event, payload: payload, tag: tag)
      log_action(tag, event, payload, action)
    rescue => exception
      log_action(tag, event, payload, action, exception)
    end

    private

    def log_action(tag, event, payload, action, exception = nil)
      tag = "[#{tag}]"

      error(tag, "#{action.action_name} (#{action.repository_name}):")
      error(tag, "Event: #{event}")
      error(tag, "action#event_name: #{action.event_name}")
      error(tag, "action#hubbit_config: #{action.hubbit_config}")
      error(tag, "action#trigger_if_event: #{action.method(:trigger_if_event).source_location}")
      error(tag, "action#trigger_if_true: #{action.method(:trigger_if_true).source_location}")
      return unless exception

      error(tag, "Payload: #{payload}")
      error(tag, "Exception: #{exception}")
      exception.backtrace.each { |line| error(tag, line) }
    end

    def error(tag, message)
      Hubbit.logger.error("#{tag} #{message}")
    end
  end
end
