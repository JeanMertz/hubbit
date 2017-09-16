# frozen_string_literal: true

RSpec.describe Action do
  test_action 'add_hard_size_limit_to_pr'

  it { is_expected.to trigger_on_event 'github.pull_request' }
end
