require 'hubbit/sources/base'

module Hubbit
  module Source
    # Cron
    #
    # This class represents the Cron source. It returns three objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    # * helpers - array of modules, to be included in the action
    #
    class Cron < Base
      def name
        'cron'
      end

      def helpers
        super.push(ActionHelpers)
      end

      # ActionHelpers
      #
      # helpers specific to GitHub source events.
      #
      module ActionHelpers
        def hubbit_config
          nil
        end
      end
    end
  end
end
