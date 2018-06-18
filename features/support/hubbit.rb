# frozen_string_literal: true

require_relative '../../app'

def app
  Hubbit::App.adapter
end

unless ENV['DEBUG']
  TESTLOG = StringIO.new
  def Hubbit.log_output
    TESTLOG
  end

  After { TESTLOG.truncate(0) }
end

SLACK_POSTS = {} # rubocop:disable Style/MutableConstant

# NoOpHTTPClient is used by the Slack client during tests to skip the actual
# sending of messages.
#
class NoOpHTTPClient
  def self.post(_uri, body = {})
    data = JSON.parse(body[:payload])

    text = [data['text']]
    data['attachments'].to_a.each do |attachment|
      text << attachment.flatten.flatten.map { |a| a.respond_to?(:to_a) ? a.to_a : a }.flatten.join
    end

    SLACK_POSTS[data['channel']] = text.join
  end
end

module Hubbit
  module Source
    class Base
      # :no-doc:
      module BaseActionHelpers
        def slack
          @slack ||= Slack::Notifier.new(ENV['SLACK_WEBHOOK_URL'], http_client: NoOpHTTPClient)
        end
      end
    end

    class GitHub
      # :no-doc:
      module ActionHelpers
        def services_team_name
          'services-test'
        end
      end
    end
  end
end

# disable HTTP caching during test-runs to be able to randomly order the tests
stack = Faraday::RackBuilder.new do |builder|
  builder.use Octokit::Response::RaiseError
  builder.adapter Faraday.default_adapter
end

Octokit.middleware = stack
