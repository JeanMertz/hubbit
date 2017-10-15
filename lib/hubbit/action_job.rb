# frozen_string_literal: true

require 'sucker_punch'
require 'tmpdir'

require 'hubbit/action'

# :no-doc:
module Hubbit
  # ActionJob runs `Action`s concurrently using Celluloid Actors
  #
  class ActionJob
    include SuckerPunch::Job
    workers 4

    def perform(action, source)
      tag = SecureRandom.hex(4)

      Dir.mktmpdir do |dir|
        action = Hubbit.actions[action].new(
          name: action, source: source, uuid: SecureRandom.uuid, workdir: dir
        )

        break unless action.run? || action.debug

        status = action.run? ? 'RUNNING' : 'DEBUG'
        log("[#{action.action_name}]: #{status}", tag: tag)

        action.run! if action.run?
        log_action(tag, source, action)
      end
    rescue => exception
      log_action(tag, source, action, exception)
    end

    private

    def log_action(tag, source, action, exception = nil)
      basic_logs(source, tag)
      hubbit_config_logs(action, tag) if action.respond_to?(:hubbit_config) && action.run?
      event_payload_logs(source, tag) if exception || action.debug
      octokit_logs(exception, tag)    if exception.is_a?(Octokit::Error)
      exception_logs(exception, tag)  if exception
    end

    def basic_logs(source, tag)
      log("#{'source:'.rjust(14)} #{source.location}", tag: tag)
    end

    def hubbit_config_logs(action, tag)
      log("#{'hubbit_config:'.rjust(14)} #{action.hubbit_config.to_json}", tag: tag)
    end

    def event_payload_logs(source, tag)
      log("#{'payload:'.rjust(14)} #{source.payload.to_json}", tag: tag, level: :error)
    end

    def octokit_logs(exception, tag)
      h = exception.instance_variable_get(:@response).response.headers

      %w[X-Ratelimit-Limit X-Ratelimit-Remaining X-Ratelimit-Reset].each do |name|
        log("#{"#{name}:".rjust(14)} #{h[name]}", tag: tag, level: :error)
      end
    end

    def exception_logs(exception, tag)
      log("#{'exception:'.rjust(14)} #{exception}", tag: tag, level: :error)
      exception.backtrace.each { |line| log(line, tag: tag, level: :error) }
    end

    def log(message, tag: SecureRandom.hex(4), level: :info)
      Hubbit.logger.send(level, "[#{tag}] #{message}")
    end
  end
end
