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

    payload['team']['name'] != 'services' && !all_labels_deleted
  end

  def action
    LABELS.each { |name| gh.delete_label!(repository_name, name) }
  end

  private

  def all_labels_deleted
    (LABELS & gh.labels(repository_name).map(&:name)).empty?
  end
end
