# frozen_string_literal: true

require 'timecop'

Given('time is frozen at $time') do |time|
  Timecop.freeze Time.parse(time).utc
end

After do
  Timecop.return
end
