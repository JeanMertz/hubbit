Then(/^the action "([^"]*)" should( not)? have fired$/) do |event, negate|
  string = negate ? 'skipped' : 'RUNNING'

  TESTLOG.rewind
  assert TESTLOG.any? { |line| line.match(/#{event}.*?#{string}/) }
end

Given(/^I am testing the "([^"]*)" action$/) do |action|
  Hubbit::EventsResource.any_instance.expects(:action_paths).returns(["actions/#{action}.rb"])
end
