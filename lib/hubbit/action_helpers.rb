require 'json'
require 'octokit'
require 'slack-notifier'
require 'yaml'

module Hubbit
  # ActionHelpers
  #
  # Helper methods to use within an action
  #
  module ActionHelpers
    def gh
      @gh ||= Octokit::Client.new
    end

    def repository_name
      payload['repository']['full_name']
    end

    def services_team_name
      'services'
    end

    def action_name
      File.basename(action_path, '.rb')
    end

    def payload
      JSON.parse(request.body.to_s)
    end

    def slack
      @slack ||= Slack::Notifier.new(
        ENV['SLACK_WEBHOOK_URL'],
        username: 'Hubbit',
        icon_emoji: ':blendle:'
      )
    end

    def day_period
      case Time.now.hour
      when 6..11 then 'morning'
      when 12..16 then 'afternoon'
      when 17..23 then 'evening'
      else 'night'
      end
    end

    def hubbit_config
      @config ||= (
        return unless (content = gh.contents(repository_name, path: '.hubbit.yml'))

        content = Base64.decode64(content.content)
        YAML.load(content) || nil
      )
    rescue Octokit::NotFound
      nil
    end
  end
end
