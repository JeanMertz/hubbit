# frozen_string_literal: true

require_relative '../test_helper'

describe Action do
  subject { Class.new(Action).new('add_hard_size_limit_to_pr') }

  def action
    subject
  end

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      value(action.trigger_if_event).must_equal 'github.pull_request'
    end
  end

  describe '#trigger_if_true' do
    states = {
      ['closed', true, true, true] => false,
      ['closed', true, true, false] => false,
      ['closed', true, false, true] => false,
      ['closed', false, true, true] => false,
      ['open', true, true, true] => true,
      ['open', true, true, false] => false,
      ['open', true, false, true] => false,
      ['open', false, true, true] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do # rubocop:disable RSpec/ExampleLength
        action.stub :pr, 'state' => state[0] do
          action.stub :action_enabled?, state[1] do
            action.stub :pr_opened?, state[2] do
              action.stub :exceeds_allowed_size?, state[3] do
                value(action.trigger_if_true).must_equal outcome
              end
            end
          end
        end
      end
    end
  end

  describe '#action' do
    # TODO: Find a way to test this without having to rely on functionality of
    #       external methods.
    it 'calls correct methods' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :close_pull_request, true, ['repo', 0]
      gh.expect :add_comment, true, ['repo', 0, 'hello world']

      action.stub :comment, 'hello world' do
        action.stub :gh, gh do
          action.action
          gh.verify
        end
      end
    end
  end

  describe '#close_pr' do
    it 'correctly calls gh#close_pull_request' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :close_pull_request, true, ['repo', 0]
      action.stub :gh, gh do
        value(action.close_pr).must_equal true
        gh.verify
      end
    end
  end

  describe '#mention_pr_owner' do
    it 'correctly calls gh#add_comment' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :add_comment, true, ['repo', 0, 'hello world']
      action.stub :comment, 'hello world' do
        action.stub :gh, gh do
          value(action.mention_pr_owner).must_equal true
          gh.verify
        end
      end
    end
  end

  describe '#user' do
    it 'returns nil when no payload is provided' do
      value(action.user).must_be_nil
    end

    it 'returns the user found in the provided payload' do
      action.stub :payload, 'pull_request' => { 'user' => { 'login' => 'bartsimpson' } } do
        value(action.user).must_equal 'bartsimpson'
      end
    end
  end

  describe '#comment' do
    it 'returns a string' do
      value(action.comment).must_be_instance_of String
    end
  end

  describe '#pr' do
    it 'returns the pull_request details' do
      action.stub :payload, 'pull_request' => true do
        value(action.pr).must_equal true
      end
    end
  end

  describe '#exceeds_allowed_size?' do
    it 'returns false without an explicit label configuration' do
      action.stub :label_config, {} do
        value(action.exceeds_allowed_size?).must_equal false
      end
    end

    it 'returns false if current size does not exceed max configured size' do
      action.stub :pr_calculated_size, 10 do
        action.stub :label_config, 'max' => 10 do
          value(action.exceeds_allowed_size?).must_equal false
        end
      end
    end

    it 'returns true if current size exceeds max configured size' do
      action.stub :pr_calculated_size, 11 do
        action.stub :label_config, 'max' => 10 do
          value(action.exceeds_allowed_size?).must_equal true
        end
      end
    end
  end

  describe '#pr_opened?' do
    it 'returns true for "opened" action' do
      action.stub :payload, 'action' => 'opened' do
        value(action.pr_opened?).must_equal true
      end
    end

    it 'returns false for other actions' do
      action.stub :payload, 'action' => 'closed' do
        value(action.pr_opened?).must_equal false
      end
    end
  end

  describe '#action_enabled?' do
    it 'returns false if the action is not explicitly enabled' do
      value(action.action_enabled?).must_equal false
    end

    it 'returns true when explicitly enabled' do
      action.stub :hubbit_config, 'add_hard_size_limit_to_pr' => true do
        value(action.action_enabled?).must_equal true
      end
    end
  end

  describe '#deprecated_max_allowed_size_label' do
    it 'returns "size/L" if no "max_allowed_size" is configured' do
      value(action.deprecated_max_allowed_size_label).must_equal 'size/L'
    end

    it 'returns "size/M" if "max_allowed_size" is configured' do
      action.stub :config, 'max_allowed_size' => 'm' do
        value(action.deprecated_max_allowed_size_label).must_equal 'size/M'
      end
    end
  end

  describe '#max_allowed_size_label' do
    it 'returns the configured "max_allowed_size_label", if set' do
      action.stub :config, 'max_allowed_size_label' => 'hands/HUUUGE' do
        value(action.max_allowed_size_label).must_equal 'hands/HUUUGE'
      end
    end

    it 'returns "deprecated_max_allowed_size_label" if "max_allowed_size_label" is missing' do
      action.stub :deprecated_max_allowed_size_label, 'size/L' do
        value(action.max_allowed_size_label).must_equal 'size/L'
      end
    end
  end

  describe '#config' do
    it 'returns an empty hash if "hubbit_config" is undefined' do
      value(action.config).must_equal({})
    end

    it 'returns the config of the current action' do
      action.stub :hubbit_config, 'add_hard_size_limit_to_pr' => true do
        value(action.config).must_equal true
      end
    end
  end

  describe '#label_config' do
    it 'returns an empty hash if no label config can be found' do
      value(action.label_config).must_equal({})
    end

    it 'returns the matching label configuration' do
      action.stub :max_allowed_size_label, 'size/L' do
        action.stub :configured_pr_size_labels, [{ 'name' => 'size/M' }, { 'name' => 'size/L' }] do
          value(action.label_config).must_equal 'name' => 'size/L'
        end
      end
    end
  end
end
