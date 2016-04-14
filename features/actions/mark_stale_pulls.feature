Feature: mark_stale_pulls
  @wip @vcr
  Scenario: Trigger action when there are unprocessed stale pulls
    When the "cron" event "weekday_0800" is triggered
    Then the action "mark_stale_pulls" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skips action when all stale pulls have already been processed
    When the "cron" event "weekday_0800" is triggered
    Then the action "mark_stale_pulls" should not have fired
    And the status code should be "204"
