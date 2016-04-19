# due to the fact that this action calls _all_ pulls/issues in `blendle/test`,
# this scenario is constantly out-of-date when new pulls/issues are created.
#
# This test is disabled for now, until we have a better way of testing this.
#
@wip
Feature: mark_stale_pulls
  @vcr
  Scenario: Trigger action when there are unprocessed stale pulls
    When the "cron" event "weekday_0800" is triggered
    Then the action "mark_stale_pulls" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skips action when all stale pulls have already been processed
    When the "cron" event "weekday_0800" is triggered
    Then the action "mark_stale_pulls" should not have fired
    And the status code should be "204"
