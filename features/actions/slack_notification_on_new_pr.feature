Feature: slack_notification_on_new_pr

  @vcr
  Scenario: Trigger action when a new PR is opened
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "pull_request": {
          "html_url": "https://github.com/baxterthehacker/public-repo/pull/1"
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
    Then the slack notification containing body "https://github.com/baxterthehacker/public-repo/pull/1" has fired in "erik-test"
    And the action "slack_notification_on_new_pr" should have fired
    And the status code should be "204"
