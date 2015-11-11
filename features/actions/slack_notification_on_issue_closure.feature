Feature: slack_notification_on_issue_closure
  @vcr
  Scenario: Trigger action when an issue in any respository is closed
    When the "github" event "issues" is triggered:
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
    Then the slack notification containing body "just closed issue" has fired in "closed-issues"
    And the action "slack_notification_on_issue_closure" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action when an issue in any respository is closed with specific action config
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_closure:
        channels:
        - closed-issues
        - support-closed-issues
      """
    When the "github" event "issues" is triggered:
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
    Then the slack notifications containing body "just closed issue" has fired in:
      | channel               |
      | closed-issues         |
      | support-closed-issues |
    And the action "slack_notification_on_issue_closure" should have fired
    And the status code should be "204"
