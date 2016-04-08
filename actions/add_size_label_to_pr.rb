# frozen_string_literal: true
# This action adds a "size" label to each PR, to make it easier to decide which
# PR to quickly review, and which to save for later.

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  pr_opened? || pr_synchronized_and_size_changed?
end

def action
  if !pr_opened? && current_size_label
    gh.remove_label(repository_name, payload['number'], current_size_label)
  end

  gh.add_labels_to_an_issue(repository_name, payload['number'], [issue_size_label])
end

private

def pr
  payload['pull_request']
end

def issue_size_label
  case pr['additions'] + pr['deletions']
  when 0..10     then 'size/XS'
  when 11..50    then 'size/S'
  when 51..200   then 'size/M'
  when 201..500  then 'size/L'
  when 501..2000 then 'size/XL'
  else 'size/XXL'
  end
end

def pr_opened?
  payload['action'] == 'opened'
end

def pr_synchronized_and_size_changed?
  payload['action'] == 'synchronize' && size_changed?
end

def size_changed?
  current_size_label != issue_size_label
end

def current_size_label
  @size_label ||= labels.find { |label| label.include?('size/') }
end

def labels
  gh.labels_for_issue(repository_name, payload['number']).map(&:name)
end
