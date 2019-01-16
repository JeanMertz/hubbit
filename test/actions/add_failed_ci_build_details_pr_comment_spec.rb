# frozen_string_literal: true

require_relative '../test_helper'
require 'excon'

describe Action do
  subject { Class.new(Action).new('add_failed_ci_build_details_pr_comment') }
  let(:action) { subject }

  describe '#trigger_if_event' do
    it 'returns the accepted event types' do
      action.trigger_if_event.must_equal 'generic.jenkins_build_status'
    end
  end

  describe '#trigger_if_true' do
    it 'only triggers when the build is a PR-merge build' do
      action.stub(:payload, 'job_name' => 'blendle/test/PR-1', 'build_result' => 'FAILURE') do
        action.trigger_if_true.must_equal true
      end
    end

    it 'does not trigger on regular branches' do
      action.stub(:payload, 'job_name' => 'blendle/test/master', 'build_result' => 'FAILURE') do
        action.trigger_if_true.must_equal false
      end
    end

    it 'does not trigger on successful builds' do
      action.stub(:payload, 'job_name' => 'blendle/test/master', 'build_result' => 'SUCCESS') do
        action.trigger_if_true.must_equal false
      end
    end
  end

  describe '#branch_name' do
    it 'parses the branch name from the job name' do
      action.stub(:payload, 'job_name' => 'blendle/test/PR-1') do
        action.branch_name.must_equal 'PR-1'
      end
    end
  end

  describe '#repository_name' do
    it 'parses the repository name from the job name' do
      action.stub(:payload, 'job_name' => 'blendle/test/PR-1') do
        action.repository_name.must_equal 'blendle/test'
      end
    end
  end

  describe '#issue_number' do
    it 'parses the PR number from the job name' do
      action.stub(:payload, 'job_name' => 'blendle/test/PR-1') do
        action.issue_number.must_equal 1
      end
    end
  end

  describe '#action' do
    let(:build_url) do
      'https://ci.example.org/job/blendle/job/test/job/PR-1/1/'
    end


    let(:display_url) { build_url + 'display/redirect' }
    let(:console_full_url) { build_url + 'consoleFull' }
    let(:console_text_url) { build_url + 'consoleText' }
    let(:collapsed_log) { 14.upto(103).map(&:to_s).join("\n") }
    let(:last_ten_log_lines) do
      log = <<~LOG
        104
        105
        106
        107
        108
        109
        110

        BUILD FAILED in 56s
        117 actionable tasks: 22 executed, 95 up-to-date
      LOG
      log.strip
    end

    let(:comment) do
      <<~COMMENT
        Hey,

        Your last build failed with status `FAILURE` on our CI.

        You can [view more information](#{display_url}) about your build or go directly to [the full log output](#{console_full_url}).
        I’ve also inlined some context below, for your convenience.

        Last 10 log lines:

        ```
        #{last_ten_log_lines}
        ```

        <details><summary>Click here to see the last 100 lines</summary>

        ```
        #{collapsed_log}
        #{last_ten_log_lines}
        ```
        </details>
      COMMENT
    end

    before do
      Excon.defaults[:mock] = true

      Excon.stub({
                   url: console_text_url,
                   user: 'hubbit',
                   password: 'hubbit-api-token'
                 },
                 body: fixture('console_text.log'), status: 200)
    end

    after do
      Excon.defaults[:mock] = false
      Excon.stubs.clear
    end

    it 'posts a valid comment to Github' do
      gh = Minitest::Mock.new
      gh.expect :add_comment, true, ['blendle/test', 1, comment]

      event_payload = {
        'job_name' => 'blendle/test/PR-1',
        'build_url' => build_url,
        'build_result' => 'FAILURE'
      }

      action.stub(:payload, event_payload) do
        action.stub(:gh, gh) do
          action.action
        end
      end
    end
  end
end
