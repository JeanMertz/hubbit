Feature: add_size_label_to_pr
  @vcr
  Scenario: Trigger action when PR is opened
    When the "github" event "pull_request" is triggered:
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
    When the "github" event "pull_request" is triggered:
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
    When the "github" event "pull_request" is triggered:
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

  @vcr
  Scenario: Trigger action when PR size has changed and label does not exist
    When the "github" event "pull_request" is triggered:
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

  @vcr
  Scenario: Trigger action when PR size has changed and label color does not match
    When the "github" event "pull_request" is triggered:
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

  @vcr
  Scenario: Trigger action with custom defined size labels
    Given the Hubbit config file contains:
      """yml
      github:
        pulls:
          size_labels:
          - name: all the sizes!
            color: FEF1B0
            min: 0
      """
    When the "github" event "pull_request" is triggered:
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

  @vcr
  Scenario: Trigger action with custom defined size weights
    Given the Hubbit config file contains:
      """yml
      github:
        pulls:
          size_weights:
          - pattern: "*/fixtures/*"
            weight: 0
          - pattern: "*.feature"
            weight: 0.1
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 10,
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
