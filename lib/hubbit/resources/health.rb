# frozen_string_literal: true

require 'webmachine'

# :no-doc:
module Hubbit
  # HealthResource
  #
  class HealthResource < Webmachine::Resource
    def allowed_methods
      %w[HEAD GET]
    end

    def content_types_provided
      [['application/json', :to_json]]
    end

    def to_json
      { healthy: true }.to_json
    end
  end
end
