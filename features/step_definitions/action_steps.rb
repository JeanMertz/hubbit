Given(/^I load every action$/) do
end

Given(/^I am testing the "([^"]*)" action$/) do |action|
  Hubbit.send(:remove_instance_variable, :@actions) if Hubbit.instance_variable_get(:@actions)
  Hubbit.expects(:action_paths).returns(["actions/#{action}.rb"])
end

Given(/^the Hubbit config file( does not)? exists?$/) do |negate|
  hubbit_content(negate ? nil : {})
end

Given(/^the Hubbit config file contains:$/) do |content|
  hubbit_content(YAML.load(content))
end

Then(/^the action "([^"]*)" should( not)? have fired$/) do |event, negate|
  string = negate ? 'skipped' : 'RUNNING'

  TESTLOG.rewind
  assert TESTLOG.any? { |line| line.match(/#{event}.*?#{string}/) }
end

Then(/^for each action, a feature file exists$/) do
  actions = Dir['actions/*.rb']
    .map { |p| File.basename(p, '.rb') }
    .reject { |p| p == '_example_action' }

  features = Dir['features/actions/*.feature']
    .map { |p| File.basename(p, '.feature') }

  assert_equal actions.sort, features.sort
end

Then(/^actions are named in snake_case$/) do
  Dir['actions/*.rb']
    .map { |p| File.basename(p, '.rb') }
    .all? { |p| p =~ /[a-z0-9_]/ }
end

Then(/^non\-Ruby files are not allowed as actions$/) do
  Dir['actions/*'].all? { |p| RubyVM::InstructionSequence.compile(File.read(p)) }
end

def hubbit_content(content)
  Hubbit::Action.any_instance.stubs(:hubbit_config).returns(content)
end
