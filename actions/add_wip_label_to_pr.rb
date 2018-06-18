# frozen_string_literal: true

# This action adds a "wip" label to each new PR that has no description added to
# it. A comment is also added, to explain the reason of the label.
#

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  payload['action'] == 'opened' && payload['pull_request']['body'].to_s.strip.empty?
end

def action
  add_wip_label
  mention_pr_owner
end

private

def add_wip_label
  gh.add_labels_to_an_issue(repository_name, issue_number, ['wip'])
end

def mention_pr_owner
  gh.add_comment(repository_name, issue_number, comment)
end

def user
  payload['pull_request']['user']['login']
end

def comment
  <<~EOF
    Hello @#{user}, Hubbit here, Your Friendly GitHub Automator.

    I've marked this PR as "work in progress" due to a missing description. Did you
    know that adding a description saves every developer on average 2 minutes of his
    or her time while reviewing your code?

    Please consider adding a description to this Pull Request that...

    * explains what the purpose of this code change is,
    * guides the reviewer towards the juicy parts of the diff,
    * and mentions any possible concerns you might have.

    Also think about who you want want to review your code? Maybe mention them?

    Together we can improve our code quality and development flow.

    *Happy Hackin'!*
  EOF
end
