require 'rack/utils'
require 'openssl'
require 'webmachine'
require 'webmachine/adapters/rack'
require 'hubbit/action_job'

# :no-doc:
module Hubbit
  # EventsResource
  #
  # WebMachine resource to handle GitHub events
  #
  class GithubEventsResource < Webmachine::Resource
    def allowed_methods
      %w(POST)
    end

    def is_authorized?(_) # rubocop:disable Style/PredicateName
      hex = OpenSSL::HMAC.hexdigest(
        OpenSSL::Digest.new('sha1'),
        ENV['WEBHOOK_SECRET_TOKEN'],
        request.body.to_s
      )

      Rack::Utils.secure_compare("sha1=#{hex}", request.headers['X-Hub-Signature'])
    end

    def content_types_provided
      [['application/json', :to_json]]
    end

    def process_post
      Hubbit.actions.each_key do |name|
        ActionJob.new.async.perform(
          name,
          event_name,
          request.body.to_s
        )
      end

      true
    end

    private

    def event_name
      "github.#{request.headers['X-Github-Event']}"
    end
  end

  App = Webmachine::Application.new do |app|
    app.routes do
      add %w(events github), GithubEventsResource
    end

    app.configure do |config|
      config.adapter = :Rack
    end
  end
end
