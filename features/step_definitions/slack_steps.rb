# frozen_string_literal: true

Then('the slack notifications containing body "$body" has fired in:') do |body, table|
  table.hashes.each do |row|
    step %(the slack notification containing body "#{body}" has fired in "#{row['channel']}")
  end
end

Then(/^the slack notification containing body "([^"]*)" has( not)? fired in "([^"]*)"$/) do |body, negate, channel| # rubocop:disable Metrics/LineLength
  if negate
    assert !SLACK_POSTS["##{channel}"].to_s.include?(body)
  else
    assert SLACK_POSTS.keys.include?("##{channel}")
    assert SLACK_POSTS["##{channel}"].delete("\u200b").include?(body)
  end
end

Then(/^the following slack notification has fired in "([^"]*)":$/) do |channel, expected|
  result = SLACK_POSTS["##{channel}"]

  assert_equal expected.strip, result.strip
end
