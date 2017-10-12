# frozen_string_literal: true

module Hubbit
  # ActionHelpers
  #
  # Guards to prevent running an action
  #
  module ActionTriggers
    def trigger_if_not_opted_in
      true
    end

    def trigger_if_true
      true
    end

    def trigger_if_source
      source.name
    end

    def trigger_if_event
      source.event
    end

    def trigger_if_self_event
      false
    end

    private

    def trigger_if_source?
      [trigger_if_source].flatten.any? { |t| t.to_s == source.name }
    end

    def trigger_if_event?
      [trigger_if_event].flatten.any? { |t| t.to_s == source.event }
    end

    def trigger_if_true?
      trigger_if_true == true
    end

    def trigger_if_self_event?
      trigger_if_self_event || !source.self_event?
    end

    def trigger_if_not_opted_in?
      trigger_if_not_opted_in || hubbit_config.fetch('opt-in', []).include?(action_name)
    end

    def trigger_if_allowed_by_hubbit_yml?
      return false unless hubbit_enabled?

      !hubbit_config.fetch('exclude', []).include?(action_name)
    end
  end
end
