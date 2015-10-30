require 'rack/utils'
require 'openssl'
require 'webmachine'
require 'webmachine/adapters/rack'
require 'hubbit/action'

# :no-doc:
module Hubbit
  # EventsResource
  #
  # WebMachine resource to handle GitHub events
  #
  class EventsResource < Webmachine::Resource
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
      Hubbit.actions.each do |action|
        begin
          action.run!(request)
        rescue => exception
          tag = "[#{SecureRandom.hex(4)}]"

          error(tag, "[#{action.action_name}]: error running action:")
          error(tag, "Event: #{request.headers['X-Github-Event']}")
          error(tag, "Payload: #{request.body}")
          error(tag, "Exception: #{exception}")
          exception.backtrace.each { |line| error(tag, line) }
        end
      end

      true
    end

    private

    def error(tag, message)
      Hubbit.logger.error("#{tag} #{message}")
    end
  end

  App = Webmachine::Application.new do |app|
    app.routes do
      add ['events'], EventsResource
    end

    app.configure do |config|
      config.adapter = :Rack
    end
  end
end
