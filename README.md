# Hubbit - Your Personal GitHub Automator

Hubbit is your friendly neighborhood bot, helping us automate :allthetings:
related to the Blendle GitHub organization, and all its repositories.

[![Build Status](https://app.wercker.com/status/8c9534a33b4f8133440f41635ba35977/s/master)](https://app.wercker.com/project/bykey/8c9534a33b4f8133440f41635ba35977) [![Image Repository](https://quay.io/repository/blendle/hubbit/status?token=daa44622-6951-4f27-990a-c982549ff323)](https://quay.io/repository/blendle/hubbit)

## How To Contribute

Adding actions to Hubbit is easy, although you do need to have a tiny bit of
Ruby knowledge to get going.

Every action that we have, is served from the [actions](actions/) directory. In
this directory, you can place a new file, that will be triggered whenever an
event is sent from GitHub to Hubbit.

Hubbit is subscribed to *all* [events sent by GitHub][], so any event that
GitHub tells us about, can be turned into one or more actionables.

[events sent by GitHub]: https://developer.github.com/webhooks/#events

## Actions

Creating your own action is very simple. All you have to do is add a new action
file, and define a couple of methods to get things going.

The most simple Action would be:

```ruby
module Action
  def action
    puts 'Hello, World!'
  end
end
```

This action would print `Hello, World!` to the server logs. Not particularly
useful, but hey, every tool needs a hello world example!

### Action Triggers

A *trigger* is a small snippet of code that tells Hubbit if your action should
be performed for the event sent by GitHub. A trigger is nothing more than a Ruby
method that has an expected outcome.

There are several triggers you can use to run, or skip your action on an event:

* `trigger_if_event` – this trigger prevents the action from running if the
  returned string does not match [the name of the event][] sent by GitHub or any
  other events source. The format is `SOURCE.EVENT` (ex: `github.push`,
  `trello.update_card`, `cron.daily_at_0900`). The return value an optionally be
  an array of strings, if multiple events should trigger this action.

* `trigger_if_true` – this trigger prevents the action from running if the
  method returns anything other than `true`. You can use any of the public
  methods documented below to decide the output of this trigger.

* `trigger_if_self_event` – this trigger prevents any action to be taken on an
  event initialized by the Hubbit GitHub account. It's basically a check to
  prevent infinite action loops. In some cases it might be useful to override
  this trigger (by having it return `true`), but in general, the default value
  of this trigger will work for you.

All triggers follow the simple rule: if undefined, the action will run *unless*
it is prevented to by any other defined triggers.

[the name of the event]: https://developer.github.com/webhooks/#events

### Action Helpers

Several helper methods exist to use in an action:

* `gh` – The [GitHub client][], which is already authenticated to perform
  actions against the GitHub API. This API has great power, and thus bears great
  responsibility, use it wisely.

* `action` – **required** method, called when executing your action. Your action
  script should start and end here.

* `payload` - The GitHub payload converted to a Ruby Hash. Use this to get
  contextual information related to the event you are performing an action on.

* `repository_name` – The GitHub repository name (if available) of the event
  (`blendle/frontend`).

* `services_team_name` – The GitHub team containing the "blendle-hubbit"
  account.

* `slack` – A preconfigured [Slack notifier][], to send message to our Slack
  account.

* `day_period` – The current period of the day (morning, afternoon, evening,
  night).

[GitHub client]: https://github.com/octokit/octokit.rb
[Slack notifier]: https://github.com/stevenosloan/slack-notifier
