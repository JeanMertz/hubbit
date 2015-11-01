Feature: add_needs_rebase_label_to_pr
  @vcr
  Scenario: Trigger action when PR is not closed, and is not mergeable
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 5,
        "pull_request": {
          "mergeable": false
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action when original event has no mergable information, but retry does
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 5,
        "pull_request": {
          "mergeable": null
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should have fired
    And the status code should be "204"

  Scenario: Skip action when PR is closed
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "closed",
        "number": 1,
        "pull_request": {
          "mergeable": false
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should not have fired
    And the status code should be "204"

  Scenario: Skip action when PR is mergeable
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 1,
        "pull_request": {
          "mergeable": true
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when original event has no mergable information, but retry does
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 6,
        "pull_request": {
          "mergeable": null
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when PR already has "needs rebase" label
    Given The "github" event "pull_request" is triggered:
      """json
      {
        "action": "synchronize",
        "number": 5,
        "pull_request": {
          "mergeable": false
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_needs_rebase_label_to_pr" should not have fired
    And the status code should be "204"
