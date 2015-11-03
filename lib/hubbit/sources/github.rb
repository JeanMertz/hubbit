require 'octokit'
require 'slack-notifier'
require 'yaml'

module Hubbit
  module Source
    # GitHub
    #
    # This class represents the GitHub source. It returns three objects:
    #
    # * payload - the payload sent by the source
    # * event - the event name
    # * helpers - array of modules, to be included in the action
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
        def repository_name
          payload['repository']['full_name']
        end

        def services_team_name
          'services'
        end

        def hubbit_config
          @config ||= (
            content = gh.contents(repository_name, path: '.hubbit.yml')
            content = Base64.decode64(content.content)
            YAML.load(content) || {}
          )
        rescue Octokit::NotFound
          nil
        end
      end
    end
  end
end
