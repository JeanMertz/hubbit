Feature: slack_notification_on_brains_hourly_package_failure
  Scenario: Trigger action when an issue in any respository is closed
    When the "generic" event "brains-hourly-failed" is triggered:
      """json
      {
        "output": "Hello, world!"
      }
      """
    Then the slack notification containing body "Hello, world!" has fired in "inteam"
    And the action "slack_notification_on_brains_hourly_package_failure" should have fired
    And the status code should be "204"
