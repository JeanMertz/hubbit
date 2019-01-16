# frozen_string_literal: true

require 'json'
require 'uri'
require 'excon'

# Comments on Github whenever a PR merge build fails on Jenkins

def trigger_if_event
  'generic.jenkins_build_status'
end

def trigger_if_true
  pr_build? && !successful_build? && repository_name == 'blendle/test'
end

def trigger_if_not_opted_in
  true
end

def action
  gh.add_comment(repository_name, issue_number, comment)
end

def repository_name
  job_name.rpartition('/').first
end

def branch_name
  job_name.rpartition('/').last
end

def issue_number
  return unless (pull_request = branch_name.match(/\APR-(\d+)\z/))

  pull_request[1].to_i
end

def comment
  log_lines = fetch_log_lines
  last_ten_log_lines = log_lines.last(10).join("\n")
  collapsed_log = log_lines.last(100).join("\n")
  <<~COMMENT
    Hey,

    Your last build failed with status `#{build_result}` on our CI.

    You can [view more information](#{display_url}) about your build or go directly to [the full log output](#{console_full_url}).
    I’ve also inlined some context below, for your convenience.

    Last 10 log lines:

    ```
    #{last_ten_log_lines}
    ```

    <details><summary>Click here to see the last 100 lines</summary>

    ```
    #{collapsed_log}
    ```
    </details>
  COMMENT
end

private

def build_url
  payload.fetch('build_url')
end

def display_url
  URI.join(build_url, 'display/redirect').to_s
end

def console_text_url
  URI.join(build_url, 'consoleText').to_s
end

def console_full_url
  URI.join(build_url, 'consoleFull').to_s
end

def pr_build?
  issue_number.is_a? Integer
end

def successful_build?
  build_result == 'SUCCESS'
end

def job_name
  payload.fetch('job_name')
end

def build_result
  payload.fetch('build_result')
end

# :reek:FeatureEnvy
def fetch_log_lines
  log_body = Excon.get(console_text_url,
                       user: ENV.fetch('JENKINS_USER_NAME'),
                       password: ENV.fetch('JENKINS_API_TOKEN')).body.force_encoding('utf-8')

  lines = log_body.lines.last(500).map(&:rstrip)
  artifacts_index = lines.rindex('[Pipeline] archiveArtifacts') || -1
  lines[0...artifacts_index].delete_if { |line| line.start_with?('[Pipeline]') }
end
