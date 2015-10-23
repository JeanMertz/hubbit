# This action adds a "size" label to each PR, to make it easier to decide which
# PR to quickly review, and which to save for later.
#
module Action
  def trigger_if_event
    'pull_request'
  end

  def trigger_if_true
    return unless repository_name == 'blendle/test'

    payload['action'] == 'opened'
  end

  def action
    gh.add_labels_to_an_issue(repository_name, payload['number'], [issue_size_label])
  end

  private

  def issue_size_label
    case payload['pull_request']['additions'] + payload['pull_request']['deletions']
    when 0..10     then 'size/XS'
    when 11..50    then 'size/S'
    when 51..200   then 'size/M'
    when 201..500  then 'size/L'
    when 501..2000 then 'size/XL'
    else 'size/XXL'
    end
  end
end
