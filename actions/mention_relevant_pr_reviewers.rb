# frozen_string_literal: true
#
# Mention contributors in PRs, based on who modified the changed files most
# before.  This is a rudimentary first step, more improvements are needed for
# these mentions to become more relevant.
#
# Options:
#
#   * `max_reviewers` - the maximum number of reviewers that should be mentioned
#                       (default: 3)
#   * `assign_reviewers` - whether reviewers should be "assigned" to a pull
#                          request (default: false)
#
# Example:
#
#   mention_relevant_pr_reviewers:
#     max_reviewers: 2
#     assign_reviewers: true

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  opened? && !wip? && contributors.any?
end

def action
  gh.add_comment(repository_name, issue_number, comment)
  assign_contributors if config['assign_reviewers']
end

private

def assign_contributors
  gh.update_issue(repository_name, issue_number, assignees: contributors)
end

def opened?
  payload['action'] == 'opened'
end

def wip?
  labels.include?('wip')
end

def comment
  <<~EOF
  Based on the modified files, and historical file contributions, I am tagging #{tagged_users_string} to review this PR.
  EOF
end

def tagged_users_string
  return contributors_with_at_sign.first if contributors.one?

  "#{contributors_with_at_sign[0...-1].join(', ')} and #{contributors_with_at_sign.last}"
end

def file_names
  @file_names ||= gh.pull_request_files(repository_name, issue_number).map(&:filename)
end

def committers
  @committers ||= file_names.each_with_object([]) do |path, array|
    commits    = gh.commits(repository_name, payload['pull_request']['head']['sha'], path: path)
    committers = commits.map { |c| c.author || c.committer }.map { |c| c&.login }

    array << committers.compact
  end.flatten
end

def contributors
  @contributors ||= (
    ranking = Hash.new(0)
    committers.each { |contributor| ranking[contributor] += 1 }
    ranking = ranking.sort_by(&:last).reverse.to_h.tap { |r| r.delete(payload['sender']['login']) }

    ranking.keys
           .first(20)
           .select { |contributor| gh.organization_member?(organisation, contributor) }
           .first(max_reviewers)
  )
end

def contributors_with_at_sign
  contributors.map { |contributor| "@#{contributor}" }
end

def organisation
  payload['repository']['owner']['login']
end

def labels
  @labels ||= retriable(on: Octokit::NotFound) do
    gh.labels_for_issue(repository_name, issue_number).map(&:name).map(&:downcase)
  end
end

def max_reviewers
  (config['max_reviewers'] || 3).to_i
end

def config
  hubbit_config.fetch(action_name, {})
end
