require 'json'
require 'openssl'

Given(/^The "([^"]*)" event "([^"]*)" is triggered:$/) do |source, event, payload|
  payload = JSON.parse(payload)

  if source == 'github'
    if payload.fetch('team', {}).fetch('name', nil) == 'services'
      payload['team']['name'] = 'services-test'
      puts 'DEBUG: "team.name" key found in event with value "services", ' \
           'overriding value to "services-test"' unless ENV['CI']
    end

    digest = OpenSSL::Digest.new('sha1')
    sha = OpenSSL::HMAC.hexdigest(digest, ENV['WEBHOOK_SECRET_TOKEN'], payload.to_json)

    header('X-GitHub-Event', event)
    header('X-Hub-Signature', "sha1=#{sha}")
  end

  header('content-type', 'application/json')
  send('post', "/events/#{source}", payload.to_json)
end

Then(/^the status code should be "(\d+)"$/) do |status|
  assert_equal status.to_i, last_response.status
end
