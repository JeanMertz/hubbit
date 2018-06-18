# frozen_string_literal: true

# This action closes a PR if the size is too large, as configured in the
# repository. It also provides helpful feedback to the PR author on how to
# create smaller PRs. The PR can still be re-opened without consequence.

def trigger_if_event
  'github.pull_request'
end

def trigger_if_true
  pr['state'] == 'open' &&
    action_enabled? &&
    pr_opened? &&
    exceeds_allowed_size?
end

def action
  close_pr
  mention_pr_owner
end

def close_pr
  gh.close_pull_request(repository_name, issue_number)
end

def mention_pr_owner
  gh.add_comment(repository_name, issue_number, comment)
end

def user
  payload.dig('pull_request', 'user', 'login')
end

def comment
  <<~EOF
    Hello @#{user}, Hubbit here, Your Friendly Blendle Bot.

    I've closed this PR due to the size exceeding the allowed Pull Request size
    limit in this repository.

    I know this might seem unfair, or harsh, but please remember that these rules
    are in effect due to a consensus amongst the project maintainers that any
    changes larger than the set limit will most likely result in longer review
    cycles, more sloppy reviews, and more opportunities for bugs to slip through in
    general.

    While I've closed this Pull Request, I haven't deleted your branch. Please use
    this opportunity to split up your PR into smaller chunks, and have them reviewed
    one by one.

    It's a pain at first, I know, but when we all get better at this, so will our
    productivity and happiness.

    To help you improve your Pull Requests, here are [some tips](http://blog.ploeh.dk/2015/01/15/10-tips-for-better-pull-requests/):

    * **Make it small**

      A small, focused Pull Request gives you the best chance of having it accepted.

      It takes time to properly review a Pull Request, and in general, the time it
      takes is exponential to the size; the relationship certainly isn't linear.

    * **Do only one thing**

      Just as the Single Responsibility Principle states that a class should have
      only one responsibility, so should a Pull Request address only a single
      concern.

    * **Avoid re-formatting**

      You may feel the urge to change the formatting of the existing code to fit
      'your' style. Please abstain.

      Every byte you change in the source code shows up in the diff views. If you
      really need to address white space issues, move code around within files,
      change formatting, or do other stylistic changes to the code, please do so in
      an isolated pull request that does only that.

    * **Document your reasoning**

      Self-documenting code rarely is.

      Yes, code comments are apologies, and we definitely prefer well-named
      operations, types, and values over comments. Still, when writing code, you
      often have to make decisions that aren't self-evident (particularly when
      dealing with Business 'Logic').

      Document why you wrote the code in the way you did; not what it does.

    Here are some other articles with tips on how to improve your Pull Requests:

    * Thoughtbot: [Code Review Guide](https://github.com/thoughtbot/guides/tree/master/code-review)
    * GitHub: [How to write the perfect pull request](https://github.com/blog/1943-how-to-write-the-perfect-pull-request)
    * Mutually Human: [9 Tips for Opening a Better Pull Request](https://www.mutuallyhuman.com/blog/2014/09/29/9-tips-for-opening-a-better-pull-request/)

    ps: if this is one of the rare occasions where a larger Pull Request _is_
    justified, please go ahead and re-open this PR. I will leave it alone from here
    on out. I promise.

    Together we can improve our code quality and development flow.

    *Happy Hackin'!*
  EOF
end

def pr
  payload['pull_request']
end

def exceeds_allowed_size?
  (label_config || {}).key?('max') && pr_calculated_size > label_config['max']
end

def pr_opened?
  payload['action'] == 'opened'
end

def action_enabled?
  hubbit_config.key?(action_name)
end

def deprecated_max_allowed_size_label
  'size/' + (config['max_allowed_size'] || 'L').upcase
end

def max_allowed_size_label
  config['max_allowed_size_label'] || deprecated_max_allowed_size_label
end

def config
  hubbit_config.fetch(action_name, {})
end

def label_config
  configured_pr_size_labels.find { |label| label['name'] == max_allowed_size_label } || {}
end
