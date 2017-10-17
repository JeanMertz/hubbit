# frozen_string_literal: true

module Hubbit
  module Source
    # Rubygems
    #
    # This class represents the Rubygems source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class Rubygems < Base
      def name
        'rubygems'
      end

      def location
        payload['name']
      end
    end
  end
end
