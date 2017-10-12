# frozen_string_literal: true

require_relative '../test_helper'

describe Action do
  subject { Class.new(Action).new('add_lgtm_label_to_pr') }

  # :reek:IrresponsibleModule
  class Octokit; class NotFound < StandardError; end; end

  def action
    subject
  end

  describe '#default_comment_styles' do
    it 'returns default comment styles' do
      action.stub :default_emojis, [] do
        value(action.default_comment_styles).must_equal %w[nice :shipit: lgtm :+1:]
      end
    end

    it 'adds default emoji styles' do
      action.stub :default_emojis, ['hello'] do
        value(action.default_comment_styles).must_equal %w[nice :shipit: lgtm :+1: hello]
      end
    end
  end

  describe '#default_emojis' do
    it 'returns default emoji' do
      value(action.default_emojis).must_equal %W[\u{1F44D} \u{1F389} \u{1F483} \u{1F6A2}]
    end
  end

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      value(action.trigger_if_event).must_include 'github.issue_comment'
      value(action.trigger_if_event).must_include 'github.pull_request'
      value(action.trigger_if_event).must_include 'github.pull_request_review_comment'
    end
  end

  describe '#trigger_if_true' do
    states = {
      [true, true, true, true] => false,
      [true, true, true, false] => false,
      [true, true, false, true] => false,
      [true, false, true, true] => false,
      [false, true, true, true] => true,
      [false, false, false, false] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do # rubocop:disable RSpec/ExampleLength
        action.stub :unlabeled_event?, state[0] do
          action.stub :no_lgtm_label?, state[1] do
            action.stub :count_matched?, state[2] do
              action.stub :core_contributor_lgtm?, state[3] do
                value(action.trigger_if_true).must_equal outcome
              end
            end
          end
        end
      end
    end
  end

  describe '#action' do
    it 'calls correct methods' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :add_labels_to_an_issue, true, ['repo', 0, ['lgtm']]

      action.stub :lgtm_label, 'lgtm' do
        action.stub :gh, gh do
          action.action
          gh.verify
        end
      end
    end
  end

  describe '#unlabeled_event?' do
    states = {
      { 'action' => 'unlabeled' } => true,
      { 'action' => 'opened' } => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do
        action.stub :payload, state do
          value(action.unlabeled_event?).must_equal outcome
        end
      end
    end
  end

  describe '#no_lgtm_label?' do
    states = {
      [[], 'lgtm'] => true,
      [['lgtm'], 'lgtm'] => false,
      [%w[lgtm shipit], 'lgtm'] => false,
      [%w[lgtm shipit], 'shipit'] => false
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do
        action.stub :labels, state[0] do
          action.stub :lgtm_label, state[1] do
            value(action.no_lgtm_label?).must_equal outcome
          end
        end
      end
    end
  end

  describe '#count_matched?' do
    states = {
      [%w[+1], %w[shipit], 1] => true,
      [%w[+1], %w[shipit], 2] => true,
      [%w[+1], %w[shipit], 3] => false,
      [%w[], %w[shipit], 1] => true,
      [%w[+1 +1], %w[shipit], 4] => false,
      [%w[+1 +1], %w[shipit justdoit], 4] => true
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do # rubocop:disable RSpec/ExampleLength
        action.stub :lgtm_reactions, state[0] do
          action.stub :lgtm_comments, state[1] do
            action.stub :count, state[2] do
              value(action.count_matched?).must_equal outcome
            end
          end
        end
      end
    end
  end

  describe '#core_contributor_lgtm?' do
    states = {
      [[], []] => true,
      [[], 'nedflanders'] => true,
      [['bartsimpson'], []] => false,
      [['bartsimpson'], ['nedflanders']] => false,
      [['bartsimpson'], %w[nedflanders bartsimpson]] => true
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do
        action.stub :core_contributors, state[0] do
          action.stub :lgtm_users, state[1] do
            value(action.core_contributor_lgtm?).must_equal outcome
          end
        end
      end
    end
  end

  describe '#lgtm_label' do
    it 'returns a string' do
      value(action.lgtm_label).must_be_instance_of String
    end
  end

  describe '#lgtm_comment_styles' do
    it 'correctly calls #comment_to_words' do
      action.stub :comment_to_words, ->(a) { a } do
        action.stub :config, 'types' => %w[a b c] do
          value(action.lgtm_comment_styles).must_equal 'a b c'
        end
      end
    end

    it 'uses default config if no config provided' do # rubocop:disable RSpec/ExampleLength
      action.stub :comment_to_words, ->(a) { a } do
        action.stub :config, {} do
          action.stub :default_comment_styles, %w[d e f] do
            value(action.lgtm_comment_styles).must_equal 'd e f'
          end
        end
      end
    end
  end

  describe '#lgtm_users' do
    it 'correctly merges comment and reaction users' do
      action.stub :lgtm_comments, [{ user: { login: 'bart' } }, { user: { login: 'lisa' } }] do
        action.stub :lgtm_reactions, [{ user: { login: 'ned' } }, { user: { login: 'bart' } }] do
          value(action.lgtm_users).must_equal %w[bart lisa ned]
        end
      end
    end
  end

  describe '#lgtm_comments' do
    it 'returns the correct lgtm comments' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      comment1 = { body: ':+1:', user: { login: 'bart' } }
      comment2 = { body: 'nope', user: { login: 'ned' } }

      gh.expect :issue_comments, [comment1, comment2], ['repo', 0]

      action.stub :gh, gh do
        action.stub :comment_to_words, ->(a) { a.split(' ') } do
          action.stub :lgtm_comment_styles, [':+1:'] do
            value(action.lgtm_comments).must_equal [comment1]
            gh.verify
          end
        end
      end
    end
  end

  describe '#comment_to_words' do
    states = {
      'hello world' => %w[hello world],
      ' HELLO THERE!!  ' => %w[hello there!!],
      "\u{1F44D} Hi" => %W[\u{1F44D} hi]
    }

    states.each do |state, outcome|
      it "returns #{outcome} when provided with #{state}" do
        action.stub :default_emojis, %W[\u{1F44D}] do
          value(action.comment_to_words(state)).must_equal outcome
        end
      end
    end
  end

  describe '#lgtm_reactions' do
    it 'correctly calls (cached) gh#issue_reactions' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      gh.expect :issue_reactions, true, ['repo', 0, { content: '+1' }]

      action.stub :gh, gh do
        value(action.lgtm_reactions).must_equal true
        value(action.lgtm_reactions).must_equal true
        gh.verify
      end
    end

    it 'returns empty array on Octokit::NotFound' do # rubocop:disable RSpec/ExampleLength
      gh = Minitest::Mock.new
      def gh.issue_reactions(_, _, _)
        raise Octokit::NotFound
      end

      action.stub :gh, gh do
        value(action.lgtm_reactions).must_equal []
      end
    end
  end

  describe '#labels' do
    it 'returns label names present in payload' do
      action.stub :payload, 'issue' => { 'labels' => [{ 'name' => 'wip' }, { 'name' => 'go' }] } do
        value(action.labels).must_equal %w[wip go]
      end
    end

    it 'uses gh#labels_for_issue if payload is empty' do # rubocop:disable RSpec/ExampleLength
      def action.retriable(*)
        yield
      end

      label = Minitest::Mock.new
      label.expect :name, 'wip'

      gh = Minitest::Mock.new
      gh.expect :labels_for_issue, [label], ['repo', 0]

      action.stub :payload, {} do
        action.stub :gh, gh do
          value(action.labels).must_equal ['wip']
          gh.verify
        end
      end
    end
  end

  describe '#core_contributors' do
    it 'fetches the "core-contributors" configuration' do
      action.stub :hubbit_config, 'add_lgtm_label_to_pr' => { 'core-contributors' => ['bart'] } do
        value(action.core_contributors).must_include 'bart'
      end
    end

    it 'returns an empty array if no config is provided' do
      action.stub :hubbit_config, 'add_lgtm_label_to_pr' => {} do
        value(action.core_contributors).must_equal []
      end
    end
  end

  describe '#count' do
    it 'fetches the "count" configuration' do
      action.stub :hubbit_config, 'add_lgtm_label_to_pr' => { 'count' => 2 } do
        value(action.count).must_equal 2
      end
    end

    it 'returns 1 if no config is provided' do
      action.stub :hubbit_config, 'add_lgtm_label_to_pr' => {} do
        value(action.count).must_equal 1
      end
    end
  end

  describe '#config' do
    it 'fetches the action configuration' do
      action.stub :hubbit_config, 'add_lgtm_label_to_pr' => { 'hello' => 'world' } do
        value(action.config).must_equal('hello' => 'world')
      end
    end

    it 'returns an empty hash if no config is provided' do
      action.stub :hubbit_config, {} do
        value(action.config).must_equal({})
      end
    end
  end
end
