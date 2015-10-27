Feature: Slack notification on password store update
  Background:
    Given I am testing the "slack_notification_on_password_store_update" action

  Scenario: Trigger action when repository is "blendle/password-store" and master was updated
    Given The event "push" is triggered:
      """json
      {
        "ref": "refs/heads/master",
        "repository": {
          "full_name": "blendle/password-store"
        },
        "pusher": {
          "name": "homersimpson"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "slack_notification_on_password_store_update" should have fired
    And the status code should be "204"

  Scenario: Skip action when master was not updated
    Given The event "push" is triggered:
      """json
      {
        "ref": "refs/heads/mybranch",
        "repository": {
          "full_name": "blendle/password-store"
        },
        "pusher": {
          "name": "homersimpson"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "slack_notification_on_password_store_update" should not have fired
    And the status code should be "204"

  Scenario: Skip action when a repository other than "blendle/password-store" was updated
    Given The event "push" is triggered:
      """json
      {
        "ref": "refs/heads/master",
        "repository": {
          "full_name": "blendle/test"
        },
        "pusher": {
          "name": "homersimpson"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "slack_notification_on_password_store_update" should not have fired
    And the status code should be "204"
