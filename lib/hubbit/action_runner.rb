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

      require File.expand_path(action_path)
      self.class.prepend Action
    end

    def action
      fail NotImplementedError, 'action called that does not have the `action` method defined'
    end

    private

    def run!
      unless run?
        server_log 'action triggers failed, skipping action'
        return
      end

      server_log 'action triggers passed, running action'
      action
    end

    def run?
      (trigger_if_true == true) && (trigger_if_event.to_s == request.headers['X-Github-Event'])
    end

    def server_log(msg)
      puts "[#{File.basename(action_path, '.rb')}]: #{msg}"
    end
  end
end
