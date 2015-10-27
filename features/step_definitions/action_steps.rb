require 'openssl'

Given(/^The event "([^"]*)" is triggered:$/) do |event, payload|
  digest = OpenSSL::Digest.new('sha1')
  sha = OpenSSL::HMAC.hexdigest(digest, ENV['WEBHOOK_SECRET_TOKEN'], payload)

  header('content-type', 'application/json')
  header('X-GitHub-Event', event)
  header('X-Hub-Signature', "sha1=#{sha}")
  send('post', '/events', payload.strip)
end

Then(/^the action "([^"]*)" should( not)? have fired$/) do |event, negate|
  string = negate ? 'skipped' : 'RUNNING'

  TESTLOG.rewind
  assert TESTLOG.any? { |line| line.match(/#{event}.*?#{string}/) }
end

Given(/^I am testing the "([^"]*)" action$/) do |action|
  Hubbit::EventsResource.any_instance.expects(:action_paths).returns(["actions/#{action}.rb"])
end
