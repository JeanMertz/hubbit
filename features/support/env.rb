# frozen_string_literal: true

require 'sucker_punch/testing/inline'

# rubocop:disable Metrics/LineLength
ENV['TZ']                            = 'CET'
ENV['WEBHOOK_SECRET_TOKEN']          = 'secret'
ENV['RUBYGEMS_API_KEY']              = 'secret'
ENV['GITHUB_SELF_NAME']              = 'blendle-hubbit-test'
ENV['SLACK_WEBHOOK_URL']             = 'http://localhost'
ENV['OCTOKIT_ACCESS_TOKEN']        ||= `pass show services/hubbit/blendle-hubbit-test/access-token`.strip

ENV['TRELLO_DEVELOPER_PUBLIC_KEY'] ||= `pass show services/hubbit/trello-test/developer-public-key`.strip
ENV['TRELLO_MEMBER_TOKEN']         ||= `pass show services/hubbit/trello-test/member-token`.strip
ENV['TRELLO_SELF_ID']                = '5710a91e45e087dad3d8cb41'
ENV['JENKINS_USER_NAME']             = 'hubbit'
ENV['JENKINS_API_TOKEN']               = 'hubbit-api-token'
# rubocop:enable Metrics/LineLength

# When running "action" features, and the feature is named after the action,
# make sure only that specific action runs during the test.
#
Before do |scenario|
  next unless scenario.feature.file.include?('actions/')

  action = File.basename(scenario.feature.file, '.feature')
  step %(I am testing the "#{action}" action)
  step %(the Hubbit config file exists)
end
