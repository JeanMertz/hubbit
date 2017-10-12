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
#       - 'hit it!'
#     core-contributors:
#       - bartsimpson
#

def default_comment_styles
  %w[nice :shipit: lgtm :+1:] + default_emojis
end

# TODO: make custom-emojis in config work as expected
def default_emojis
  # %w(👍 🎉 💃 🚢)
  %W[\u{1F44D} \u{1F389} \u{1F483} \u{1F6A2}]
end

def trigger_if_event
  %w[github.issue_comment github.pull_request github.pull_request_review_comment]
end

def trigger_if_true
  !unlabeled_event? && no_lgtm_label? && count_matched? && core_contributor_lgtm?
end

def action
  gh.add_labels_to_an_issue(repository_name, issue_number, [lgtm_label])
end

private

# checks if the current event is "unlabeled", this is to prevent a loop where
# someone manually removes the "lgtm" label, and Hubbit automatically adds it
# back.
#
def unlabeled_event?
  payload['action'] == 'unlabeled'
end

def no_lgtm_label?
  !labels.include?(lgtm_label)
end

def count_matched?
  lgtm_reactions.count >= count || (lgtm_comments.count + lgtm_reactions.count) >= count
end

def core_contributor_lgtm?
  core_contributors.empty? || (lgtm_users & core_contributors).any?
end

def lgtm_label
  'lgtm'
end

def lgtm_comment_styles
  comment_to_words((config['types'] || default_comment_styles).join(' '))
end

def lgtm_users
  (lgtm_comments.map { |comment| comment[:user][:login] } +
    lgtm_reactions.map { |reaction| reaction[:user][:login] }).uniq
end

def lgtm_comments
  @comments ||= gh
    .issue_comments(repository_name, issue_number)
    .select { |comment| (comment_to_words(comment[:body]) - lgtm_comment_styles).empty? }
    .uniq { |comment| comment[:user][:login] }
end

def words_regexp
  Regexp.new("[^a-z0-9:\+\s-_#{Regexp.escape(default_emojis.join)}]")
end

def comment_to_words(comment)
  comment
    .downcase
    .gsub(words_regexp, '')
    .strip
    .split(/\s+/)
end

def lgtm_reactions
  @reactions ||= gh.issue_reactions(repository_name, issue_number, content: '+1')
rescue Octokit::NotFound
  []
end

def labels
  labels = payload.dig('issue', 'labels')
  return labels.map { |l| l['name'] } unless labels.nil?

  retriable(on: Octokit::NotFound) do
    gh.labels_for_issue(repository_name, issue_number).map(&:name)
  end
end

def core_contributors
  config.fetch('core-contributors', [])
end

def count
  (config['count'] || 1).to_i
end

def config
  hubbit_config.fetch(action_name, {})
end
