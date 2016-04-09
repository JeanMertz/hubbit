# frozen_string_literal: true
require 'octokit'
require 'yaml'

module Hubbit
  module Source
    # GitHub
    #
    # This class represents the GitHub source. It returns two objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    #
    class GitHub < Base
      def name
        'github'
      end

      def location
        payload.fetch('repository', {})['full_name']
      end

      def self_event?
        payload.fetch('sender', {})['login'] == ENV['GITHUB_SELF_NAME']
      end

      def helpers
        super.push(ActionHelpers)
      end

      # ActionHelpers
      #
      # helpers specific to GitHub source events.
      #
      module ActionHelpers
        attr_reader :hubbit_config_present

        def repository_name
          payload['repository']['full_name']
        end

        def services_team_name
          'services'
        end

        def hubbit_enabled?
          hubbit_config && hubbit_config_present
        end

        def hubbit_config
          @config ||= (
            @hubbit_config_present = true
            content = gh.contents(repository_name, path: '.hubbit.yml')
            content = Base64.decode64(content.content)
            YAML.load(content) || {}
          )
        rescue Octokit::NotFound
          @hubbit_config_present = false
          {}
        end

        def repository_labels
          @repository_labels ||= gh.labels(repository_name)
        end

        def create_or_update_label(name:, color:)
          if (label = repository_labels.find { |l| l.name == name })
            gh.update_label(repository_name, name, color: color) if label.color != color
          else
            gh.add_label(repository_name, name, color)
          end
        end
      end
    end
  end
end
