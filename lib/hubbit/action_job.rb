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
      action = Hubbit.actions[action].new(name: action, source: source)
      source.helpers.each { |h| action = action.extend(h) }
      return unless action.run? || action.debug

      status = action.run? ? 'RUNNING' : 'DEBUG'
      log("[#{action.action_name}]: #{status}", tag: tag)

      action.run! if action.run?
      log_action(tag, source, action)
    rescue => exception
      log_action(tag, source, action, exception)
    end

    private

    def log_action(tag, source, action, exception = nil)
      log("#{'source:'.rjust(14)} #{source.location}", tag: tag)
      log("#{'event:'.rjust(14)} #{source.event}", tag: tag)

      if action.respond_to?(:hubbit_config) && action.run?
        log("#{'hubbit_config:'.rjust(14)} #{action.hubbit_config}", tag: tag)
      end

      if exception || action.debug
        log("#{'payload:'.rjust(14)} #{source.payload}", tag: tag, level: :error)
      end

      if exception
        log("#{'exception:'.rjust(14)} #{exception}", tag: tag, level: :error)
        exception.backtrace.each { |line| log(line, tag: tag, level: :error) }
      end
    end

    def log(message, tag: SecureRandom.hex(4), level: :info)
      Hubbit.logger.send(level, "[#{tag}] #{message}")
    end
  end
end
