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
        repo = payload.dig('repository', 'full_name')

        issue_number ? "#{repo}##{issue_number}" : repo
      end

      def issue_number
        payload['number'] || payload.dig('issue', 'number') || payload.dig('pull_request', 'number')
      end

      def self_event?
        payload.dig('sender', 'login') == ENV['GITHUB_SELF_NAME']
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

        def issue_number
          payload['number'] ||
            payload.dig('issue', 'number') ||
            payload.dig('pull_request', 'number')
        end

        def services_team_name
          'services'
        end

        def hubbit_enabled?
          hubbit_config && hubbit_config_present
        end

        def hubbit_config
          @config ||= begin
            @hubbit_config_present = true
            content = gh.contents(repository_name, path: '.hubbit.yml')
            content = Base64.decode64(content.content)
            YAML.safe_load(content) || {}
          end
        rescue Octokit::NotFound
          @hubbit_config_present = false
          {}
        end

        def pr_calculated_size
          retriable(on: Octokit::NotFound) do
            gh.pull_request_files(repository_name, issue_number).inject(0) do |size, file|
              weight = configured_pr_size_weights
                .map { |w| OpenStruct.new(w) }
                .find { |w| File.fnmatch?(w.pattern, file.filename) }&.weight || 1

              size + ((file.additions + file.deletions) * weight).floor
            end
          end
        end

        def configured_pr_size_labels
          hubbit_config.dig('github', 'pulls', 'size_labels') ||
            hubbit_default_config.dig('github', 'pulls', 'size_labels')
        end

        def configured_pr_size_weights
          hubbit_config.dig('github', 'pulls', 'size_weights') ||
            hubbit_default_config.dig('github', 'pulls', 'size_weights')
        end

        def add_label_to_issue(repo, number, name, color)
          create_or_update_label(repo: repo, name: name, color: color)
          gh.add_labels_to_an_issue(repo, number, [name])
        end

        def create_or_update_label(repo: repository_name, name:, color:)
          gh.add_label(repo, name, color)
        rescue Octokit::UnprocessableEntity
          gh.update_label(repo, name, color: color)
        end
      end
    end
  end
end
