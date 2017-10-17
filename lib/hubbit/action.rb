# frozen_string_literal: true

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

      klass = Class.new(Action).tap do |c|
        c.class_eval { include ActionTriggers }
        c.class_eval(File.read(path))
      end

      [name, klass]
    end.to_h
  end

  # Action represents a single action defined in the `actions/` directory.
  #
  class Action
    class NotImplementedError < StandardError; end

    extend Forwardable
    delegate(payload: :source)

    attr_reader :action_name, :source, :action_uuid, :workdir

    def initialize(name:, source:, uuid:, workdir:)
      @action_name = name
      @source = source
      @action_uuid = uuid
      @workdir = workdir

      source.helpers.each { |helper| extend(helper) }
    end

    def debug
      ENV['DEBUG']
    end

    def action
      raise NotImplementedError, 'action called that does not have the `action` method defined'
    end

    def run!
      action
    end

    def run?
      @run ||= trigger_if_self_event? &&
        trigger_if_source? &&
        trigger_if_event? &&
        trigger_if_allowed_by_hubbit_yml? &&
        trigger_if_not_opted_in? &&
        trigger_if_true?
    end
  end
end
