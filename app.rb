# frozen_string_literal: true

ENV['TZ'] ||= 'UTC'

%w[
  GITHUB_SELF_NAME
  OCTOKIT_ACCESS_TOKEN
  RUBYGEMS_API_KEY
  SLACK_WEBHOOK_URL
  TRELLO_DEVELOPER_PUBLIC_KEY
  TRELLO_MEMBER_TOKEN
  TRELLO_SELF_ID
  WEBHOOK_SECRET_TOKEN
].each { |env| raise LoadError, "missing: #{env}" if ENV[env].to_s.empty? }

$LOAD_PATH.unshift(File.join(__dir__, 'lib'))
$VERBOSE = nil

require 'bundler'
Bundler.setup

require 'faraday-http-cache'
require 'hubbit/setup'
require 'logger'
require 'sucker_punch'
require 'rack/utils'
require 'webmachine'
require 'webmachine/adapters/rack'
require 'hubbit/resources/health'
require 'hubbit/resources/events'

# :no-doc:
class CustomFormater < Logger::Formatter
  def call(_severity, time, _progname, msg)
    "#{time} - #{msg2str(msg)}\n"
  end
end

# Hubbit
#
# Automate all the GitHub things!
#
module Hubbit
  def self.log_output
    $stdout
  end

  def self.logger
    @logger ||= begin
      logger = Logger.new(log_output).tap do |log|
        log.progname = 'hubbit'
        log.formatter = CustomFormater.new
        log.level = Logger::DEBUG
      end

      SuckerPunch.logger = logger
      logger
    end
  end

  App = Webmachine::Application.new do |app|
    app.routes do
      add %w[health], HealthResource
      add %w[events container], ContainerEventsResource
      add %w[events cron], CronEventsResource
      add %w[events generic], GenericEventsResource
      add %w[events github], GithubEventsResource
      add %w[events trello], TrelloEventsResource
      add %w[events rubygems], RubygemsEventsResource
    end

    app.configure do |config|
      config.adapter = :Rack
    end
  end
end

stack = Faraday::RackBuilder.new do |builder|
  builder.use Faraday::HttpCache, serializer: Marshal, shared_cache: false
  builder.use Octokit::Response::RaiseError
  builder.adapter Faraday.default_adapter
end

Octokit.middleware = stack
Octokit.auto_paginate = true
