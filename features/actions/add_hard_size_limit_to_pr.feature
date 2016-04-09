Feature: add_hard_size_limit_to_pr
  @vcr
  Scenario: Trigger action when the opened PR exceeds the size limit
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size: 'S'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
          "additions": 50,
          "deletions": 1,
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_hard_size_limit_to_pr" should have fired
    And the status code should be "204"

  Scenario: Skip action when PR is not opened
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size: 'S'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchornized",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
          "additions": 50,
          "deletions": 1,
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_hard_size_limit_to_pr" should not have fired
    And the status code should be "204"

  Scenario: Skip action when PR is opened with an acceptable size
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size: 'M'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
          "additions": 100,
          "deletions": 90,
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_hard_size_limit_to_pr" should not have fired
    And the status code should be "204"

  Scenario: Skip action when not configured
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
          "additions": 10000,
          "deletions": 10000,
          "user": {
            "login": "bartsimpson"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_hard_size_limit_to_pr" should not have fired
    And the status code should be "204"
