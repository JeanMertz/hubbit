Feature: add_hard_size_limit_to_pr
  @vcr
  Scenario: Trigger action when the opened PR exceeds the size limit
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size_label: 'size/S'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 10,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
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
        max_allowed_size_label: 'size/S'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchornized",
        "number": 10,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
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

  @vcr
  Scenario: Skip action when PR is opened with an acceptable size
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size_label: 'size/M'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 12,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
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
        "number": 10,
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

  @vcr
  Scenario: Correctly handle PR size when using variable `size_weights`
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size_label: 'size/S'

      github:
        pulls:
          size_weights:
          - pattern: 'features/*'
            weight: 0.1
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 12,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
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

  @vcr
  Scenario: Use deprecated `max_allowed_size` config when present
    Given the Hubbit config file contains:
      """yml
      add_hard_size_limit_to_pr:
        max_allowed_size: 'L'
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 10,
        "repository": {
          "full_name": "blendle/test"
        },
        "pull_request": {
          "state": "open",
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
