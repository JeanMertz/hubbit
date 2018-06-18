# frozen_string_literal: true

require 'hubbit/sources/github'

module Hubbit
  # GithubEventsResource
  #
  # WebMachine resource to handle GitHub events
  #
  class GithubEventsResource < EventsResource
    def is_authorized?(_header) # rubocop:disable Naming/PredicateName
      hex = OpenSSL::HMAC.hexdigest(
        OpenSSL::Digest.new('sha1'),
        ENV['WEBHOOK_SECRET_TOKEN'],
        request.body.to_s
      )

      Rack::Utils.secure_compare("sha1=#{hex}", request.headers['X-Hub-Signature'])
    end

    private

    def event_name
      request.headers['X-Github-Event']
    end

    def source_class
      Source::GitHub
    end
  end
end
