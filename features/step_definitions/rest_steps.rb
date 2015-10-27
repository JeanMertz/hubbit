Then(/^the status code should be "(\d+)"$/) do |status|
  assert_equal last_response.status, status.to_i
end
