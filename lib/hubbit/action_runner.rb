require 'hubbit/action_helpers'
require 'hubbit/action_triggers'

module Hubbit
  # EventsResource
  #
  # WebMachine resource to handle GitHub events
  #
  class ActionRunner
    class NotImplementedError < StandardError; end
    include ActionHelpers
    include ActionTriggers

    attr_reader :action_path, :request

    def initialize(action_path, request)
      @action_path = action_path
      @request     = request

      singleton_class.send(:load, File.expand_path(action_path))
      singleton_class.send(:prepend, Action)
    end

    def action
      fail NotImplementedError, 'action called that does not have the `action` method defined'
    end

    def run!
      unless run?
        server_log 'skipped'
        return
      end

      server_log 'RUNNING'
      action
    end

    private

    def run?
      trigger_if_self_event? &&
        trigger_if_event? &&
        trigger_if_allowed_by_hubbit_yml? &&
        trigger_if_true?
    end

    def trigger_if_event?
      [trigger_if_event].flatten.any? { |t| t.to_s == request.headers['X-Github-Event'] }
    end

    def trigger_if_true?
      trigger_if_true == true
    end

    def trigger_if_self_event?
      trigger_if_self_event || payload['sender']['login'] != ENV['GITHUB_SELF_NAME']
    end

    def trigger_if_allowed_by_hubbit_yml?
      hubbit_config && !hubbit_config.fetch('exclude', []).include?(action_name)
    end

    def server_log(msg)
      Hubbit.logger.info "[#{action_name}]: #{msg}"
    end
  end
end
