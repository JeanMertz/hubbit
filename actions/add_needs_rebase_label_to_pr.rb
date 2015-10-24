# This action adds a "size" label to each PR, to make it easier to decide which
# PR to quickly review, and which to save for later.
#
module Action
  def trigger_if_event
    'pull_request'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    !%w(opened closed).include?(payload['action']) && not_mergeable?
  end

  def action
    gh.add_labels_to_an_issue(repository_name, payload['number'], ['needs rebase'])
  end

  private

  def not_mergeable?
    payload['pull_request']['mergeable'] == false
  end
end
