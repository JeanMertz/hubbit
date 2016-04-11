# frozen_string_literal: true
require 'sucker_punch/testing/inline'

ENV['TZ']                   = 'CET'
ENV['WEBHOOK_SECRET_TOKEN'] = 'secret'
ENV['GITHUB_SELF_NAME']     = 'blendle-hubbit-test'
ENV['SLACK_WEBHOOK_URL']    = 'http://localhost'
ENV['OCTOKIT_ACCESS_TOKEN'] ||= `pass show services/hubbit/blendle-hubbit-test/access-token`.strip

# When running "action" features, and the feature is named after the action,
# make sure only that specific action runs during the test.
#
Before do |scenario|
  next unless scenario.feature.file.include?('actions/')

  action = File.basename(scenario.feature.file, '.feature')
  step %(I am testing the "#{action}" action)
  step %(the Hubbit config file exists)
end
