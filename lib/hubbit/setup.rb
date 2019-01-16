# frozen_string_literal: true

require 'octokit'
require 'retriable/core_ext/kernel'
require 'trello'

# required ENV values
%w[
  GITHUB_SELF_NAME
  JENKINS_API_TOKEN
  JENKINS_USER_NAME
  OCTOKIT_ACCESS_TOKEN
  RUBYGEMS_API_KEY
  SLACK_WEBHOOK_URL
  TRELLO_DEVELOPER_PUBLIC_KEY
  TRELLO_MEMBER_TOKEN
  TRELLO_SELF_ID
  WEBHOOK_SECRET_TOKEN
].each { |env| raise LoadError, "missing env variable: #{env}" if ENV[env].to_s.empty? }

Encoding.default_internal = Encoding::UTF_8
Encoding.default_external = Encoding::UTF_8

Trello.configure do |config|
  config.developer_public_key = ENV['TRELLO_DEVELOPER_PUBLIC_KEY']
  config.member_token = ENV['TRELLO_MEMBER_TOKEN']
end

Retriable.configure do |config|
  config.tries = 5
  config.max_elapsed_time = 120 # 2 minutes
  config.on = [StandardError, Octokit::NotFound]
  config.on_retry = proc do |exception, try|
    Hubbit.logger.send(
      :error,
      "#{exception.class}: '#{exception.message}' - #{try} tries using Retriable."
    )
  end
end
