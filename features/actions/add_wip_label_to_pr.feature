Feature: add_wip_label_to_pr
  @vcr
  Scenario: Trigger action when PR is opened without a description
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "body": "",
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_wip_label_to_pr" should have fired
    And the status code should be "204"

  Scenario: Skip action when PR is not opened
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchornized",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "body": "",
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_wip_label_to_pr" should not have fired
    And the status code should be "204"

  Scenario: Skip action when PR is opened with a description
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "body": "Hello, world!",
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_wip_label_to_pr" should not have fired
    And the status code should be "204"
