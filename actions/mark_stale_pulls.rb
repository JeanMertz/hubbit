# frozen_string_literal: true

# This action adds a "stale" label to PRs that have been inactive for too long.
# It will also inform the author how to handle such a situation.

include Hubbit::Source::GitHub::ActionHelpers # rubocop:disable Style/MixinUsage

STALE_PULL_LABEL = 'stale'
STALE_PERIOD = 7 * 24 * 60 * 60 # 7 days ago

def trigger_if_event
  'cron.weekday_0800'
end

def trigger_if_true
  unprocessed_stale_pulls.any?
end

def action
  add_stale_labels
  mention_pr_owners
end

private

def add_stale_labels
  unprocessed_stale_pulls.each do |pull|
    add_label_to_issue(pull.base.repo.full_name, pull.number, STALE_PULL_LABEL, 'AFAFAF')
  rescue Octokit::NotFound
    true # we have no access to this repository, moving on...
  end
end

def mention_pr_owners
  unprocessed_stale_pulls.each do |pull|
    next if pull_has_stale_comment?(pull)

    gh.add_comment(pull.base.repo.full_name, pull.number, comment(pull))
  rescue Octokit::NotFound
    true # we have no access to this repository, moving on...
  end
end

def comment(pull)
  <<~EOF
    Hello @#{pull.user.login}, Hubbit here, Your Friendly Blendle Bot.

    I've marked this Pull Request as `stale` as it hasn't been updated in a while :sleeping:.

    Here are some actions you can take to recover from this enormous stigma I just
    placed on your Pull Request reputation:

    * **Merge** this Pull Request if you think it is ready to be rolled out to
      production.

    * **@-mention** the people that you think can move this Pull Request forward.

    * **Close** this Pull Request if it is no longer valid. Remember, you can always
      re-open a Pull Request at a later point in time.

    Together we can improve our code quality and development flow.

    *Happy Hackin'!*
  EOF
end

def unprocessed_stale_pulls
  @unprocessed_stale_pulls ||= begin
    pulls = gh.repos(nil, sort: 'pushed', direction: 'desc', per_page: 1000)
    pulls.map! { |repo| repo.rels[:pulls].get(uri: { state: 'open' }).data }
    pulls.flatten!
    pulls.select! { |pull| pull.updated_at < (Time.now - STALE_PERIOD) }
    pulls.reject! { |pull| pull_label_names(pull).include?(STALE_PULL_LABEL) }

    pulls
  end
end

def pull_has_stale_comment?(pull)
  pull.rels[:comments].get.data.any? do |comment|
    comment.user.login == ENV['GITHUB_SELF_NAME'] && comment.body.include?(':sleeping:')
  end
end

def pull_label_names(pull)
  pull.rels[:issue].get.data.labels.map(&:name)
end
