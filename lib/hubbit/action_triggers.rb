module Hubbit
  # ActionHelpers
  #
  # Guards to prevent running an action
  #
  module ActionTriggers
    def trigger_if_true
      true
    end

    def trigger_if_event
      request.headers['X-Github-Event']
    end

    def trigger_if_self_event
      false
    end

    private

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
  end
end
