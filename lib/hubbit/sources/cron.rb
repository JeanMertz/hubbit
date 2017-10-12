# frozen_string_literal: true

require 'hubbit/sources/base'

module Hubbit
  module Source
    # Cron
    #
    # This class represents the Cron source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class Cron < Base
      def name
        'cron'
      end
    end
  end
end
