Feature: add_size_label_to_pr
  @vcr
  Scenario: Trigger action when PR is opened
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "pull_request": {
          "additions": 10,
          "deletions": 10
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_size_label_to_pr" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when PR is not opened and no size change happened
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 1,
        "pull_request": {
          "additions": 1,
          "deletions": 1
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_size_label_to_pr" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action when PR size has changed
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 1,
        "pull_request": {
          "additions": 100,
          "deletions": 100
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_size_label_to_pr" should have fired
    And the status code should be "204"
