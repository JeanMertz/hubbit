# frozen_string_literal: true

require_relative '../test_helper'

describe Action do
  subject { Action.new('_example_action') }

  def action
    subject
  end

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      value(action.trigger_if_event).must_equal 'github.pull_request'
    end
  end

  describe '#trigger_if_true' do
    it 'returns false' do
      value(action.trigger_if_true).must_equal false
    end
  end

  describe '#action' do
    it 'calls correct methods' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :add_labels_to_an_issue, true, ['repo', 0, ['size/S']]

      action.stub :issue_size_label, 'size/S' do
        action.stub :gh, gh do
          action.action
          gh.verify
        end
      end
    end
  end

  describe '#issue_size_label' do
    it 'returns smallest size without data' do
      value(action.issue_size_label).must_equal 'size/XS'
    end

    it 'returns the correct size based on payload' do
      action.stub :payload, 'pull_request' => { 'additions' => 16, 'deletions' => 16 } do
        value(action.issue_size_label).must_equal 'size/M'
      end
    end
  end
end
