# This action deletes all default labels from each repository the "services"
# team is added to.
#
module Action
  LABELS = [
    'bug',
    'duplicate',
    'enhancement',
    'help wanted',
    'invalid',
    'question',
    'wontfix'
  ].freeze

  def trigger_if_event
    'team_add'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    payload['team']['name'] != services_team_name && default_labels_exist?
  end

  def action
    LABELS.each { |name| delete_label(name) }
  end

  private

  def delete_label(name)
    return unless remote_labels.include?(name)

    gh.delete_label!(repository_name, name)
  end

  def default_labels_exist?
    (LABELS & remote_labels).any?
  end

  def remote_labels
    @remote_labels ||= gh.labels(repository_name).map(&:name)
  end
end
