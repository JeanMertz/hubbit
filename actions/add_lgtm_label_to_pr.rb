# This action adds a "lgtm" label to each PR, as soon as a "lgtm" or ":+1:"
# commment is made.
#
module Action
  def trigger_if_event
    'issue_comment'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    lgtm_comments.include?(payload['comment']['body'].strip) && !labels.include?(lgtm_label)
  end

  def action
    gh.add_labels_to_an_issue(repository_name, payload['issue']['number'], [lgtm_label])
  end

  private

  def lgtm_label
    'lgtm'
  end

  def lgtm_comments
    %w(lgtm :+1:)
  end

  def labels
    payload['issue']['labels'].map { |l| l['name'] }
  end
end
