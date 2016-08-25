# frozen_string_literal: true
# This action adds a "lgtm" status to each PR, as soon as the PR is marked as
# "looks good to merge", the status is updated to "success".
#

def debug
  true
end

def trigger_if_self_event
  true
end

def trigger_if_not_opted_in
  false
end

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  %w(opened labeled unlabeled synchronize).include?(payload['action'])
end

def action
  lgtm_label? ? mark_success! : mark_pending!
end

private

def lgtm_label?
  labels.include?(lgtm_label)
end

def mark_success!
  create_status('success', 'PR approved by reviewers to merge')
end

def mark_pending!
  create_status('pending', 'PR not yet approved: missing LGTM label')
end

def create_status(status, description)
  gh.create_status(
    repository_name,
    payload['pull_request']['head']['sha'],
    status,
    context: 'Hubbit',
    description: description
  )
end

def lgtm_label
  'lgtm'
end

def labels
  gh.labels_for_issue(repository_name, payload['number']).map(&:name)
end
