require 'timecop'

Given('time is frozen at $time') do |time|
  Timecop.freeze Time.parse(time)
end

After do
  Timecop.return
end
