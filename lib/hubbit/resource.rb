require 'rack/utils'
require 'openssl'
require 'webmachine'
require 'webmachine/adapters/rack'
require 'hubbit/action_runner'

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
      action_paths.each do |path|
        begin
          ActionRunner.new(path, request).send(:run!)
        rescue => exception
          Hubbit.logger.error "[#{File.basename(path, '.rb')}]: error running action:"
          Hubbit.logger.error "Event: #{request.headers['X-Github-Event']}"
          Hubbit.logger.error "Payload: #{request.body}"
          Hubbit.logger.error exception
        end
      end

      true
    end

    private

    def action_paths
      Dir['actions/*.rb']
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
