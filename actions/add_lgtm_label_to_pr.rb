# frozen_string_literal: true
# This action adds a "lgtm" label to each PR, as soon as the PR is marked as
# "looks good to merge".
#
# Options:
#
#   * `count` - the number of "lgtm" comments required for the label to be added
#               (default: 1)
#   * `types` - array of comment strings that count as an "lgtm" comment
#               (default: :+1:, :shipit:, lgtm)
#
# Example:
#
#   add_lgtm_label_to_pr:
#     count: 3
#     types:
#       - ':shipit:'
#       - ':+1:'

def default_comment_styles
  %W(lgtm :+1: :shipit: \u{1F44D})
end

def trigger_if_event
  'github.issue_comment'
end

def trigger_if_true
  lgtm_comment? && no_lgtm_label? && count_matched?
end

def action
  gh.add_labels_to_an_issue(repository_name, payload['issue']['number'], [lgtm_label])
end

private

def lgtm_comment?
  lgtm_comment_styles.include?(payload['comment']['body'].strip)
end

def no_lgtm_label?
  !labels.include?(lgtm_label)
end

def count_matched?
  count == 1 || lgtm_comment_count >= count
end

def lgtm_label
  'lgtm'
end

def lgtm_comment_styles
  config['types'] || default_comment_styles
end

def lgtm_comment_count
  gh.issue_comments(repository_name, payload['issue']['number'])
    .select { |comment| lgtm_comment_styles.include?(comment[:body].strip) }
    .uniq { |comment| comment[:user][:login] }
    .count
end

def labels
  payload['issue']['labels'].map { |l| l['name'] }
end

def count
  (config['count'] || 1).to_i
end

def config
  hubbit_config.fetch(action_name, {})
end
