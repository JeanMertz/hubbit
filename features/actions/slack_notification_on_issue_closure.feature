Feature: slack_notification_on_issue_closure
  Scenario: Trigger action when an issue in any respository is closed
    Given The "github" event "issues" is triggered:
      """json
      {
        "action": "closed",
        "issue": {
        },
        "repository": {
        },
        "sender": {
        }
      }
      """
    Then the action "slack_notification_on_issue_closure" should have fired
    And the status code should be "204"
