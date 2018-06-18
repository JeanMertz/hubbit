# frozen_string_literal: true

# mention_trello_card_in_issues
#
# When a GitHub link to an issue or pull is posted in a Trello card, add a
# comment on that issue/pull with a link to the relevant card.
#
# The repository of the issue or pull is **required** to have a `.hubbit.yml`
# config file. If one is missing, no comment is made. This prevents Hubbit from
# commenting in repositories that don't want this integration.
#
# TODO: support multiple Github links in a single text object
#
# Options:
#
#   * `types` - array of issue types (`pull` and/or `issue`) to support
#               (default: both)
#
# Example:
#
# mention_trello_card_in_issues:
#   types:
#   - pull
#   - issue
#

def trigger_if_event
  %w[trello.comment_card
     trello.update_comment
     trello.update_card
     trello.create_check_item
     trello.update_check_item
     trello.add_attachment_to_card]
end

def trigger_if_true
  gh_link.present? &&
    repository_contains_hubbit_config? &&
    issue_type_allowed? &&
    !trello_card_mentioned?
end

def action
  gh.add_comment(repository_name, issue_id, comment)
end

private

def comment
  <<~EOF
    This #{issue_or_pr} was just mentioned in the Trello card "[#{card_name}](#{card_link})" on the [#{board_name}](#{board_link}) board.
  EOF
end

def trello_card_mentioned?
  issue = gh.issue(repository_name, issue_id)
  return true if issue.body.include?(card_link)

  issue.rels[:comments].get.data.any? { |c| c.body.include?(card_link) }
rescue Octokit::NotFound
  # if we're here, it means Hubbit has to access to the GitHub repository
  # mentioned in the Trello card. Returning `true` here, so that
  # `trigger_if_true` returns `false.
  #
  true
end

def repository_contains_hubbit_config?
  !github_hubbit_config.nil?
end

def issue_type_allowed?
  types.empty? || types.include?(issue_type)
end

def gh_link
  card_text[%r{https://github.com/[^/]+/[^/]+/(?:pull|issues)/\d+}]
end

def repository_name
  gh_link[%r{https://github.com/([^/]+/[^/]+)}, 1]
end

def issue_id
  gh_link[/(\d+)$/, 1]
end

def issue_type
  gh_link[/(pull|issues)/, 1]
end

def issue_or_pr
  issue_type == 'pull' ? 'PR' : 'issue'
end

def card_text
  d = payload.dig('action', 'data')
  d['text'] || d.dig('checkItem', 'name') || d.dig('card', 'desc') || d.dig('action', 'text') ||
    d.dig('attachment', 'url') || ''
end

def card_link
  'https://trello.com/c/' + payload.dig('action', 'data', 'card', 'shortLink')
end

def board_link
  'https://trello.com/b/' + payload.dig('action', 'data', 'board', 'shortLink')
end

def card_name
  payload.dig('action', 'data', 'card', 'name')
end

def board_name
  payload.dig('action', 'data', 'board', 'name')
end

def types
  github_hubbit_config.fetch('types', [])
end

def github_hubbit_config
  @github_hubbit_config ||= begin
    content = gh.contents(repository_name, path: '.hubbit.yml')
    content = Base64.decode64(content.content)
    content = YAML.safe_load(content) || {}
    content['mention_trello_card_in_issues'] || {}
  end
rescue
  nil
end
