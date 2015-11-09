# This action deletes all default labels from each repository the "services"
# team is added to.

def labels
  [
    'bug',
    'duplicate',
    'enhancement',
    'help wanted',
    'invalid',
    'question',
    'wontfix'
  ].freeze
end

def trigger_if_event
  'github.team_add'
end

def trigger_if_true
  payload['team']['name'] != services_team_name && default_labels_exist?
end

def action
  labels.each { |name| delete_label(name) }
end

private

def delete_label(name)
  return unless remote_labels.include?(name)

  gh.delete_label!(repository_name, name)
end

def default_labels_exist?
  (labels & remote_labels).any?
end

def remote_labels
  @remote_labels ||= gh.labels(repository_name).map(&:name)
end
