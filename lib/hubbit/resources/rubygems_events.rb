# frozen_string_literal: true

require 'hubbit/sources/rubygems'

module Hubbit
  # RubygemsEventsResource
  #
  # WebMachine resource to handle Rubygems events
  #
  class RubygemsEventsResource < EventsResource
    def is_authorized?(_header) # rubocop:disable Naming/PredicateName
      expected_token = Digest::SHA256.new
      expected_token << [event_name, gem_info['version'], ENV['RUBYGEMS_API_KEY']].join('')

      Rack::Utils.secure_compare(expected_token.to_s, request.headers['Authorization'])
    end

    private

    def gem_info
      JSON.parse(request.body.to_s)
    rescue JSON::ParserError
      {}
    end

    def event_name
      gem_info['name']
    end

    def source_class
      Source::Rubygems
    end
  end
end
