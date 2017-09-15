# frozen_string_literal: true

require 'octokit'
require 'retriable/core_ext/kernel'
require 'trello'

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
