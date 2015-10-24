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
  end
end
