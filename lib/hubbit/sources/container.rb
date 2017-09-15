# frozen_string_literal: true

require 'hubbit/sources/base'

module Hubbit
  module Source
    # Container
    #
    # This class represents the Container source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class Container < Base
      def name
        'container'
      end
    end
  end
end
