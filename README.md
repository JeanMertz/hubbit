# Hubbit - Your Automator Bot

Hubbit is your friendly bot, helping you script and automate a lot of workflows
and application that provide webhook integration.

In a nutshell, Hubbit exposes HTTP endpoints, and can be scripted to act on any
of the events being sent to those endpoints.

Currently, it supports the following _types_ of events:

* Github
* Trello
* Cron
* Docker
* Rubygems

[![Build Status](https://ci.blendle.io/buildStatus/icon?job=blendle/hubbit/master)](https://ci.blendle.io/job/blendle/job/hubbit/job/master/)

## How To Contribute

Adding actions to Hubbit is easy, although you do need to have a tiny bit of
Ruby knowledge to get going.

Every action that Hubbit knows about, is served from the [actions](actions/)
directory. In this directory, you can place a new file, that will be triggered
whenever an event is sent to Hubbit.

## Actions

Creating your own action is very simple. All you have to do is add a new action
file, and define a couple of methods to get things going.

The most simple Action would be:

```ruby
def action
  puts 'Hello, World!'
end
```

This action would print `Hello, World!` to the server logs. Not particularly
useful, but hey, every tool needs a hello world example!

### Action Triggers

A _trigger_ is a small snippet of code that tells Hubbit if your action should
be performed for the particular event it received. A trigger is nothing more
than a Ruby method that has an expected outcome.

There are several triggers you can use to run, or skip your action on an event:

* `trigger_if_source` – this trigger prevents the action from running if the
  returned string does not match the source of the event. Examples of valid
  values are `cron`, `github`, `trello`. The return value can optionally be an
  array of strings, if multiple sources should trigger this action.

* `trigger_if_event` – this trigger prevents the action from running if the
  returned string does not match [the name of the event][] sent by GitHub or any
  other events source. The format is `SOURCE.EVENT` (ex: `github.push`,
  `trello.update_card`, `cron.daily_at_0900`). The return value can optionally
  be an array of strings, if multiple events should trigger this action.

* `trigger_if_true` – this trigger prevents the action from running if the
  method returns anything other than `true`. You can use any of the public
  methods documented below to decide the output of this trigger. Or you can
  program your own checks in Ruby to get the expected return value.

* `trigger_if_self_event` – this trigger prevents any action to be taken on an
  event initialized by the Hubbit account which is used to perform actions with
  one of the configured clients ([octokit][] for GitHub or [ruby-trello][] for
  Trello). It's basically a check to prevent infinite action loops. In some
  cases it might be useful to override this trigger (by having it return
  `true`), but in general, the default value of this trigger will work for you.

* `trigger_if_not_opted_in` – trigger marks action as "opt-in" when this returns
  `false`. The Hubbit configuration file requires an action to be listed in the
  `opt-in` array for an action that is marked explicitly as opt-in to be
  triggered. Defaults to `true`, meaning every action is opt-out by default.

All triggers follow the simple rule: if undefined, the action will run _unless_
it is prevented to by any other defined triggers.

### Action Variables

Several variables are available by default inside an action:

* `action_name` – The name of the current action.

* `action_uuid` – A universally unique ID, which can be used if you need to
  work with shared storage, but want each execution of an action to have its own
  namespace to work in.

* `workdir` – A local path available only to the currently running action. It is
  not shared with any other actions, or other instances of the same action.

* `payload` – The GitHub payload converted to a Ruby Hash. Use this to get
  contextual information related to the event you are performing an action on.

* `repository_name` – The GitHub repository name (if available) of the event
  (`blendle/frontend`).

* `issue_number` – The GitHub issue or pull number (if available).

* `services_team_name` – The GitHub team containing the "blendle-hubbit"
  account.

* `day_period` – The current period of the day (morning, afternoon, evening,
  night).

### Action Helpers

Several helper methods exist to use in an action:

* `gh` – The [github client][], which is already authenticated to perform
  actions against the GitHub API. This API has great power, and thus bears great
  responsibility, use it wisely.

* `slack` – A preconfigured [slack notifier][], to send message to our Slack
  account.

* `trello` – The preconfigured [ruby-trello][] library, ready to be used to
  perform actions on boards to which the specified auth token has access.

* `action` – **required** method, called when executing your action. Your action
  script should start and end here.

* `local_repository(name)` – If called with an `ORG/REPO` argument, it will 
  clone the repository to a temporary location, giving you the possibility to
  work with the repository locally, and potentially pushing up changes. For more
  details, see the _Local Git Access_ chapter next.

### Local Git Access

When using the `local_repository` helper, you can access a Git repository
locally while an action is running.

Calling the helper returns a `Git::Repository` object you can use. It exposes
the following methods: 

* `fetch` – retrieve git details from the remote Git server

* `exists?` – if passed in a filename, returns if that file exists

* `checkout` – If passed in a Git refs, checks out that ref. If it does not
  exist, a branch with that name is created.

* `execute` – If passed a string, that string is executed in a shell within the
  path of the repository.

* `modified?` – If passed in a filename, returns a boolean, indicating if the
  file has been changed (`git status`)

* `stage` – If passed in a filename, stages that file to be committed.

* `commit` – Requires a `message` keyword argument, commits the current staged
  files to the currently checked-out branch

* `push` – pushes the current branch to the remote (using the same branch name)

See [`lib/git/repository.rb`](lib/git/repository.rb) for some other helpers that
could be useful to you. If all else fails, you can use the `repo` method, which
gives access to the underlying [`Rugged::Repository`][rr] object.

[the name of the event]: https://developer.github.com/webhooks/#events
[octokit]: https://github.com/octokit/octokit.rb
[ruby-trello]: https://github.com/jeremytregunna/ruby-trello
[github client]: https://github.com/octokit/octokit.rb
[slack notifier]: https://github.com/stevenosloan/slack-notifier
[rr]: http://www.rubydoc.info/github/libgit2/rugged/Rugged/Repository
