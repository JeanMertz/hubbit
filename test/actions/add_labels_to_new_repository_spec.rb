# frozen_string_literal: true

require_relative '../test_helper'

describe Action do
  subject { Class.new(Action).new('add_labels_to_new_repository') }

  def action
    subject
  end

  describe '::LABELS' do
    it 'returns a hash of labels' do
      value(action.class::LABELS).must_be_instance_of Hash
    end
  end

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      value(action.trigger_if_event).must_equal 'github.team_add'
    end
  end

  describe '#trigger_if_true' do
    states = {
      [{}, 'flanders', false] => false,
      [{}, 'flanders', true] => false,
      [{ 'team' => { 'name' => 'simpsons' } }, 'flanders', false] => false,
      [{ 'team' => { 'name' => 'simpsons' } }, 'flanders', true] => true,
      [{ 'team' => { 'name' => 'simpsons' } }, 'simpsons', false] => false,
      [{ 'team' => { 'name' => 'simpsons' } }, 'simpsons', true] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do # rubocop:disable RSpec/ExampleLength
        action.stub :payload, state[0] do
          action.stub :services_team_name, state[1] do
            action.stub :labels_mismatch?, state[2] do
              value(action.trigger_if_true).must_equal outcome
            end
          end
        end
      end
    end
  end

  describe '#action' do
    it 'calls correct methods' do # rubocop:disable RSpec/ExampleLength
      labels = {}
      action.class.stub_const :LABELS, 'S' => 0, 'M' => 1, 'L' => 2 do
        action.stub :add_label, ->(k, v) { labels[k] = v } do
          action.action
        end

        value(labels).must_equal action.class::LABELS
      end
    end
  end

  describe '#add_label' do
    it 'returns nil if label already exists' do
      action.stub :remote_labels, ['wip'] do
        value(action.add_label('wip', 'red')).must_be_nil
      end
    end

    it 'adds label if label is missing' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :add_label, true, %w[repo wip red]

      action.stub :remote_labels, [] do
        action.stub :gh, gh do
          action.add_label('wip', 'red')
          gh.verify
        end
      end
    end
  end

  describe '#labels_mismatch?' do
    states = {
      [%w[todo], { 'wip' => 'red' }] => true,
      [%w[todo wip], { 'wip' => 'red' }] => false,
      [%w[todo wip], { 'wip' => 'red', 'todo' => 'white' }] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do
        action.stub :remote_labels, state[0] do
          action.class.stub_const :LABELS, state[1] do
            value(action.labels_mismatch?).must_equal outcome
          end
        end
      end
    end
  end

  describe '#remote_labels' do
    it 'returns (cached) remote labels' do # rubocop:disable RSpec/ExampleLength
      label = Minitest::Mock.new
      label.expect :name, 'wip'

      gh = Minitest::Mock.new
      gh.expect :labels, [label], ['repo']

      action.stub :gh, gh do
        value(action.remote_labels).must_equal ['wip']
        value(action.remote_labels).must_equal ['wip']
        gh.verify
        label.verify
      end
    end
  end
end
