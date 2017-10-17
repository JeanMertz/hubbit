# frozen_string_literal: true

require 'excon'
require 'json'
require 'octokit'
require 'slack-notifier'
require 'trello'

require 'hubbit/git/repository'

module Hubbit
  module Source
    # Base
    #
    # The base source, inherited by specific source classes.
    #
    class Base
      attr_reader :request_uri, :event_name

      def initialize(request_context:, event:)
        @raw_payload = request_context[:body]
        @request_uri = request_context[:uri]
        @event_name  = event
      end

      def event
        [name, @event_name].join('.')
      end

      def payload
        JSON.parse(@raw_payload)
      rescue JSON::ParserError
        {}
      end

      def helpers
        [BaseActionHelpers]
      end

      def self_event?
        false
      end

      def location
        nil
      end

      # BaseActionHelpers
      #
      # helper methods available to all actions
      #
      module BaseActionHelpers
        def gh
          @gh ||= Octokit::Client.new
        end

        def trello
          ::Trello
        end

        def slack
          @slack ||= Slack::Notifier.new(
            ENV['SLACK_WEBHOOK_URL'],
            username: 'Hubbit',
            icon_emoji: ':blendle:'
          )
        end

        # :reek:UtilityFunction
        def local_repository(repo_name)
          Git::Repository.new(name: repo_name, workdir: workdir, gh: gh)
        end

        def day_period
          case Time.now.hour
          when 6..11 then 'morning'
          when 12..16 then 'afternoon'
          when 17..23 then 'evening'
          else 'night'
          end
        end

        def hubbit_enabled?
          true
        end

        def hubbit_config
          {}
        end

        def hubbit_default_config
          @default_config ||= YAML.load_file(File.expand_path('../config.yml', __dir__))
        rescue SyntaxError
          {}
        end
      end
    end
  end
end
