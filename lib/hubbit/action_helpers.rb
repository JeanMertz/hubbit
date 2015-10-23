require 'json'
require 'octokit'

module Hubbit
  # ActionHelpers
  #
  # Helper methods to use within an action
  #
  module ActionHelpers
    def gh
      @gh ||= Octokit::Client.new
    end

    def repository_name
      payload['repository']['full_name']
    end

    def payload
      JSON.parse(request.body.to_s)
    end
  end
end
