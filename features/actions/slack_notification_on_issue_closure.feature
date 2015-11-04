Feature: slack_notification_on_issue_closure
  @vcr
  Scenario: Trigger action when an issue in any respository is closed
    Given the "github" event "issues" is triggered:
      """json
      {
        "action": "closed",
        "issue": {
          "url": "https://api.github.com/repos/blendle/test/issues/2",
          "number": 2,
          "title": "Spelling error in the README file"
        },
        "repository": {
          "full_name": "blendle/test",
          "url": "https://api.github.com/repos/blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "slack_notification_on_issue_closure" should have fired
    And the status code should be "204"
