# frozen_string_literal: true
# This action adds a "needs rebase" label to an unmergable PR, helping
# developers to spot PRs that could use a rebase.

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  payload['action'] != 'closed' && !mergeable? && !needs_rebase_label?
end

def action
  gh.add_labels_to_an_issue(repository_name, payload['number'], ['needs rebase'])
end

private

def mergeable?
  return payload['pull_request']['mergeable'] unless payload['pull_request']['mergeable'].nil?

  retrieve_mergeable_status
end

# The value of the mergeable attribute can be true, false, or null. If the value
# is null, this means that the mergeability hasn't been computed yet, and a
# background job was started to compute it. Give the job a few moments to
# complete, and then submit the request again.
#
def retrieve_mergeable_status
  5.times do
    pr = gh.pull(repository_name, payload['number'])

    return pr.mergeable unless pr.mergeable.nil?
    sleep 2
  end

  true
end

def needs_rebase_label?
  labels.include?('needs rebase')
end

def labels
  gh.labels_for_issue(repository_name, payload['number']).map(&:name)
end
