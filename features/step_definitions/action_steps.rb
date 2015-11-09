Given(/^I load every action$/) do
end

Given(/^I am testing the "([^"]*)" action$/) do |action|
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

Given(/^the Hubbit config file contains:$/) do |content|
  hubbit_content(content)
end

Then(/^the action "([^"]*)" should( not)? have fired$/) do |event, negate|
  next unless defined?(TESTLOG)

  string = negate ? 'skipped' : 'RUNNING'

  TESTLOG.rewind
  assert TESTLOG.any? { |line| line.match(/#{event}.*?#{string}/) }
end

Then('these actions should have fired:') do |table|
  next unless defined?(TESTLOG)

  table.hashes.each do |row|
    TESTLOG.rewind
    assert TESTLOG.any? { |line| line.match(/#{row['action']}.*?RUNNING/) }
  end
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

def hubbit_content(content) # rubocop:disable Metrics/MethodLength
  body = {
    name: '.hubbit.yml',
    path: '.hubbit.yml',
    sha: '8b137891791fe96927ad78e64b0aad7bded08bdc',
    size: 1,
    url: 'https://api.github.com/repos/blendle/test/contents/.hubbit.yml?ref=master',
    html_url: 'https://github.com/blendle/test/blob/master/.hubbit.yml',
    git_url: 'https://api.github.com/repos/blendle/test/git/blobs/8b137891791fe96927ad78e64b0aad7bded08bdc',
    download_url: 'https://raw.githubusercontent.com/blendle/test/master/.hubbit.yml?token=AOoaf64IlUZCDZ9RUkOY-XmVLKOicjzGks5WM1JfwA%3D%3D',
    type: 'file',
    content: Base64.encode64(content.to_s),
    encoding: 'base64',
    _links:
    {
      self: 'https://api.github.com/repos/blendle/test/contents/.hubbit.yml?ref=master',
      git: 'https://api.github.com/repos/blendle/test/git/blobs/8b137891791fe96927ad78e64b0aad7bded08bdc',
      html: 'https://github.com/blendle/test/blob/master/.hubbit.yml'
    }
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
