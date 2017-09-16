# frozen_string_literal: true

require 'rspec'
require 'matchers'

#
# Class Action provides a stub in which the relevant action file is evaluated.
#
class Action
end

#
# Module Helpers provides a set of utility functions to be used when
# unit-testing actions.
#
module Helpers
  def test_action(name)
    path = File.expand_path(File.join('actions', name + '.rb'))

    klass = Class.new.tap do |c|
      c.class_eval(File.read(path))
    end

    subject { klass.new }
  end
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups

  config.extend Helpers
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand config.seed
end
