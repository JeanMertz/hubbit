Feature: slack_notification_on_new_feature

  @vcr
  Scenario: Trigger action when a new PR is opened that contains Cucumber features
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 13,
        "pull_request": {
          "state": "open",
          "html_url": "https://github.com/blendle/test/pull/13"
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
    Then the following slack notification has fired in "proposals":
      """
      eterps: Adds Cucumber test and Hello world command https://github.com/blendle/test/pull/13
      """
    And the action "slack_notification_on_new_feature" should have fired
    And the status code should be "204"
