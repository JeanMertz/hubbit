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

    def content_types_provided
      [['application/json', :to_json]]
    end

    def process_post
      Dir['actions/*.rb'].each do |path|
        begin
          ActionRunner.new(path, request).send(:run!)
        rescue => e
          $stderr.puts "[#{File.basename(path, '.rb')}]: error running action:"
          $stderr.puts e.message
          $stderr.puts e.backtrace
        end
      end

      true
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
