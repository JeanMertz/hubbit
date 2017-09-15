# frozen_string_literal: true

require 'octokit'
require 'slack-notifier'
require 'yaml'

module Hubbit
  module Source
    # Generic
    #
    # This class represents the Generic source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class Generic < Base
      def name
        'generic'
      end
    end
  end
end
