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
  create_missing_label
  remove_existing_size_label
  add_size_label
end

private

# trigger_if_true

def pr_opened?
  payload['action'] == 'opened'
end

def pr_synchronized_and_size_changed?
  payload['action'] == 'synchronize' && size_changed?
end

def size_changed?
  current_size_label&.name != issue_size_label['name']
end

# action

def create_missing_label
  create_or_update_label(name: issue_size_label['name'], color: issue_size_label['color'])
end

def remove_existing_size_label
  return if pr_opened? || !current_size_label

  gh.remove_label(repository_name, issue_number, current_size_label.name)
end

def add_size_label
  gh.add_labels_to_an_issue(repository_name, issue_number, [issue_size_label['name']])
end

# helpers

def issue_size_label
  configured_size_labels.find do |label|
    pr_size >= label['min'] && (label['max'] ? pr_size <= label['max'] : true)
  end
end

def pr_size
  @pr_size ||= begin
    weights = configured_size_weights.map { |w| OpenStruct.new(w) }

    retriable(on: Octokit::NotFound) do
      gh.pull_request_files(repository_name, issue_number).inject(0) do |size, file|
        weight = weights.find { |w| File.fnmatch?(w.pattern, file.filename) }&.weight || 1

        size + ((file.additions + file.deletions) * weight).floor
      end
    end
  end
end

def current_size_label
  issue_labels.find { |label| configured_size_labels.map { |l| l['name'] }.include?(label.name) }
end

def issue_labels
  @issue_labels ||= gh.labels_for_issue(repository_name, issue_number)
end

def configured_size_labels
  hubbit_config.dig('github', 'pulls', 'size_labels') || default_size_labels
end

def default_size_labels
  hubbit_default_config.dig('github', 'pulls', 'size_labels')
end

def configured_size_weights
  hubbit_config.dig('github', 'pulls', 'size_weights') || default_size_weights
end

def default_size_weights
  hubbit_default_config.dig('github', 'pulls', 'size_weights')
end
