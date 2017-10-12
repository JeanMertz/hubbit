# frozen_string_literal: true

require 'json'
require 'openssl'

Given('the "$source" event "$event" is triggered') do |source, event|
  step %(the "#{source}" event "#{event}" is triggered:), '{}'
end

Given('the "$source" event "$event" is triggered:') do |source, event, payload|
  payload = JSON.parse(payload)
  header('content-type', 'application/json')

  if source == 'github'
    if payload.fetch('team', {}).fetch('name', nil) == 'services'
      payload['team']['name'] = 'services-test'
      unless ENV['CI']
        puts 'DEBUG: "team.name" key found in event with value "services", ' \
             'overriding value to "services-test"'
      end
    end

    digest = OpenSSL::Digest.new('sha1')
    sha = OpenSSL::HMAC.hexdigest(digest, ENV['WEBHOOK_SECRET_TOKEN'], payload.to_json)

    header('X-GitHub-Event', event)
    header('X-Hub-Signature', "sha1=#{sha}")
  elsif source == 'trello'
    if payload.dig('action', 'idMemberCreator') == '57102186ef0f14f904c26e6b'
      payload['action']['idMemberCreator'] = '5710a91e45e087dad3d8cb41'
      unless ENV['CI']
        puts 'DEBUG: "action.idMemberCreator" key found in event from user ' \
             '"hubbit", overriding with value for user "hubbittest"'
      end
    end

    payload['action']['type'] = event.camelize(:lower)
  elsif source == 'cron'
    header('X-Cron-Event', event)
    header('Authorization', 'supersecret')
  elsif source == 'container'
    header('X-Container-Event', event)
    header('Authorization', 'supersecret')
  else
    header('X-Event', event)
    header('Authorization', 'supersecret')
  end

  send('post', "/events/#{source}", payload.to_json)
end

Then('the status code should be "$status"') do |status|
  assert_equal status.to_i, last_response.status
end
