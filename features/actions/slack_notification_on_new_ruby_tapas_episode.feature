Feature: slack_notification_on_new_ruby_tapas_episode

  @vcr
  Scenario: Trigger action when "cron.hourly" event is triggered
    Given time is frozen at 13/02/2017 14:00
    When the "cron" event "hourly" is triggered
    Then the slack notification containing body "Episode" has fired in "developers"
    And the action "slack_notification_on_new_ruby_tapas_episode" should have fired
    And the status code should be "204"
