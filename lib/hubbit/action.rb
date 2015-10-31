require 'hubbit/action_helpers'
require 'hubbit/action_triggers'

# :no-doc:
module Hubbit
  def self.action_paths
    Dir['actions/*.rb']
  end

  def self.actions
    @actions ||= action_paths.map do |path|
      name = File.basename(path, '.rb')
      path = File.expand_path(path)

      klass = Class.new(Action) do
        include ActionHelpers
        include ActionTriggers

        binding.eval(File.read(path), path)
      end

      [name, klass]
    end.to_h
  end

  # Action represents a single action defined in the `actions/` directory.
  #
  class Action
    class NotImplementedError < StandardError; end
    attr_reader :action_name, :event_name, :raw_payload

    def initialize(name:)
      @action_name = name
    end

    def action
      fail NotImplementedError, 'action called that does not have the `action` method defined'
    end

    def run!(event:, payload:, tag: SecureRandom.hex(4))
      @event_name  = event
      @raw_payload = payload.to_s

      unless run?
        server_log(tag, 'skipped')
        return
      end

      server_log(tag, 'RUNNING')
      action
    end

    private

    def run?
      trigger_if_self_event? &&
        trigger_if_event? &&
        trigger_if_allowed_by_hubbit_yml? &&
        trigger_if_true?
    end

    def server_log(tag, msg)
      Hubbit.logger.info "[#{tag}] *** [#{action_name}]: #{msg}"
    end
  end
end
