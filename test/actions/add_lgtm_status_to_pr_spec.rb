# frozen_string_literal: true

require_relative '../test_helper'

describe Action do
  subject { Class.new(Action).new('add_lgtm_status_to_pr') }

  def action
    subject
  end

  describe '#trigger_if_self_event' do
    it 'returns true' do
      value(action.trigger_if_self_event).must_equal true
    end
  end

  describe '#trigger_if_not_opted_in' do
    it 'returns true' do
      value(action.trigger_if_not_opted_in).must_equal false
    end
  end

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      value(action.trigger_if_event).must_equal 'github.pull_request'
    end
  end

  describe '#trigger_if_true' do
    states = {
      'opened' => true,
      'labeled' => true,
      'unlabeled' => true,
      'synchronize' => true,
      'closed' => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when payload action is #{state}" do
        action.stub :payload, 'action' => state do
          value(action.trigger_if_true).must_equal outcome
        end
      end
    end
  end

  describe '#action' do
    states = {
      true => 'mark_success!',
      false => 'mark_pending!'
    }

    states.each do |state, outcome|
      it "calls #{outcome} when lgtm_label? returns #{state}" do
        action.stub :lgtm_label?, state do
          action.stub outcome, true do
            value(action.action).must_equal true
          end
        end
      end
    end
  end

  describe '#lgtm_label?' do
    states = {
      ['lgtm'] => true,
      ['hello'] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when labels returns #{state}" do
        action.stub :labels, state do
          action.stub :lgtm_label, 'lgtm' do
            value(action.lgtm_label?).must_equal outcome
          end
        end
      end
    end
  end

  describe '#mark_success!' do
    it 'correctly calls #create_status' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :create_status, true, [
        'repo',
        '1234',
        'success',
        { context: 'Hubbit', description: 'PR approved by reviewers to merge' }
      ]

      action.stub :repository_name, 'repo' do
        action.stub :payload, 'pull_request' => { 'head' => { 'sha' => '1234' } } do
          action.stub :gh, gh do
            action.mark_success!
            gh.verify
          end
        end
      end
    end
  end

  describe '#mark_pending!' do
    it 'correctly calls #create_status' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :create_status, true, [
        'repo',
        '1234',
        'pending',
        { context: 'Hubbit', description: 'PR not yet approved: missing LGTM label' }
      ]

      action.stub :repository_name, 'repo' do
        action.stub :payload, 'pull_request' => { 'head' => { 'sha' => '1234' } } do
          action.stub :gh, gh do
            action.mark_pending!
            gh.verify
          end
        end
      end
    end
  end

  describe '#create_status' do
    it 'correctly calls #gh' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :create_status, true, [
        'repo',
        '1234',
        'hello',
        { context: 'Hubbit', description: 'world' }
      ]

      action.stub :repository_name, 'repo' do
        action.stub :payload, 'pull_request' => { 'head' => { 'sha' => '1234' } } do
          action.stub :gh, gh do
            action.create_status('hello', 'world')
            gh.verify
          end
        end
      end
    end
  end

  describe '#lgtm_label' do
    it 'returns "lgtm"' do
      value(action.lgtm_label).must_equal 'lgtm'
    end
  end

  describe '#labels' do
    it 'correctly calls #gh' do # rubocop:disable RSpec/ExampleLength
      label = Minitest::Mock.new
      label.expect :name, 'wip'

      gh = Minitest::Mock.new
      gh.expect :labels_for_issue, [label], %w[repo 1]

      action.stub :repository_name, 'repo' do
        action.stub :issue_number, '1' do
          action.stub :gh, gh do
            action.labels

            gh.verify
            label.verify
          end
        end
      end
    end
  end
end
