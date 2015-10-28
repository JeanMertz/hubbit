Given(/^the "([^"]*)" client responds to "([^"]*)" with:$/) do |_, message, response|
  @gh ||= mock('gh')
  @gh.stubs(message).returns(eval(response)) # rubocop:disable Lint/Eval
  Octokit::Client.stubs(:new).returns(@gh)
end

Given(/^the "([^"]*)" client may receive the "([^"]*)" message$/) do |_, message|
  @gh ||= mock('gh')
  @gh.stubs(message)
  Octokit::Client.stubs(:new).returns(@gh)
end
