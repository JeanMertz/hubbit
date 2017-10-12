# frozen_string_literal: true

require 'rspec/expectations'

RSpec::Matchers.define :trigger_on_event do |expected|
  match do |actual|
    [actual.trigger_if_event].flatten.include?(expected)
  end
end
