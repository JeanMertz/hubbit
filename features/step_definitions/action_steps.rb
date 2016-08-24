# frozen_string_literal: true
Given('I am testing the "$action" action') do |action|
  Hubbit.send(:remove_instance_variable, :@actions) if Hubbit.instance_variable_get(:@actions)
  Hubbit.expects(:action_paths).returns(["actions/#{action}.rb"])
end

Given('I am testing these actions:') do |table|
  Hubbit.send(:remove_instance_variable, :@actions) if Hubbit.instance_variable_get(:@actions)

  actions = table.hashes.map { |row| "actions/#{row['action']}.rb" }
  Hubbit.expects(:action_paths).returns(actions)
end

Given(/^the Hubbit config file( does not)? exists?$/) do |negate|
  hubbit_content(negate ? nil : "\n")
end

Given('the Hubbit config file contains:') do |content|
  hubbit_content(content)
end

Then(/^the action "([^"]*)" should( not)? have fired$/) do |event, negate|
  next unless defined?(TESTLOG)

  method = negate ? :none? : :any?

  TESTLOG.rewind
  assert TESTLOG.to_a.send(method) { |line| line.include?("[#{event}]: RUNNING") }
end

Then(/^these actions should( not)? have fired:$/) do |negate, table|
  next unless defined?(TESTLOG)
  string = negate ? 'skipped' : 'RUNNING'

  table.hashes.each do |row|
    TESTLOG.rewind
    assert TESTLOG.any? { |line| line.match(/#{row['action']}.*?#{string}/) }
  end
end

Then('for each action, a feature file exists') do
  actions = Dir['actions/*.rb']
            .map { |p| File.basename(p, '.rb') }
            .reject { |p| p == '_example_action' }

  features = Dir['features/actions/*.feature']
             .map { |p| File.basename(p, '.feature') }

  assert_equal actions.sort, features.sort
end

Then('actions are named in snake_case') do
  Dir['actions/*.rb']
    .map { |p| File.basename(p, '.rb') }
    .all? { |p| p =~ /[a-z0-9_]/ }
end

Then('non-Ruby files are not allowed as actions') do
  Dir['actions/*'].all? { |p| RubyVM::InstructionSequence.compile(File.read(p)) }
end

def hubbit_content(content) # rubocop:disable Metrics/MethodLength
  body = {
    name: '.hubbit.yml',
    path: '.hubbit.yml',
    size: 1,
    type: 'file',
    content: Base64.encode64(content.to_s),
    encoding: 'base64'
  }

  stub_request(:get, %r{https://api\.github\.com/repos/blendle/.*?/contents/\.hubbit\.yml})
    .to_return(
      body: body.to_json,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        'X-Github-Media-Type': 'github.v3; format=json'
      },
      status: content ? 200 : 404
    )
end
