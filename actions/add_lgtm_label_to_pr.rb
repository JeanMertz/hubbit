# This action adds a "lgtm" label to each PR, as soon as a "lgtm" or ":+1:"
# commment is made.
#
module Action
  def trigger_if_event
    'issue_comment'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    %w(lgtm :+1:).include?(payload['comment']['body'].strip)
  end

  def action
    gh.add_labels_to_an_issue(repository_name, payload['issue']['number'], ['lgtm'])
  end
end
