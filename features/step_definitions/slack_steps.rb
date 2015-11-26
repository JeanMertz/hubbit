Then('the slack notifications containing body "$body" has fired in:') do |body, table|
  table.hashes.each do |row|
    step %(the slack notification containing body "#{body}" has fired in "#{row['channel']}")
  end
end

Then('the slack notification containing body "$body" has fired in "$channel"') do |body, channel|
  assert SLACK_POSTS.keys.include?("##{channel}")
  assert SLACK_POSTS["##{channel}"].include?(body)
end
