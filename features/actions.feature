Feature: actions are processed as expected
  Scenario: test action correctness
    Then for each action, a feature file exists
    And actions are named in snake_case
    And non-Ruby files are not allowed as actions

  Scenario: actions are skipped if no ".hubbit.yml" file is found
    Given I am testing the "add_needs_rebase_label_to_pr" action
    And the Hubbit config file does not exist
    When the "github" event "pull_request" is triggered:
      """json
      {
        "issue": {
          "number": 5,
          "labels": []
        },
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

  Scenario: actions are skipped if ".hubbit.yml" file explicitly excludes the action
    Given I am testing the "add_needs_rebase_label_to_pr" action
    And the Hubbit config file contains:
      """yml
      exclude:
        - add_needs_rebase_label_to_pr
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 5,
          "labels": []
        },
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

  @vcr
  Scenario: actions are executed if ".hubbit.yml" file does not exclude the action
    Given I am testing the "add_needs_rebase_label_to_pr" action
    And the Hubbit config file contains:
      """yml
      exclude:
        - add_size_label_to_pr
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "issue": {
          "number": 5,
          "labels": []
        },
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
  Scenario: actions work as expected when multiple actions are loaded
    Given I am testing these actions:
      | action                                |
      | delete_default_labels_from_repository |
      | add_labels_to_new_repository          |
    And the Hubbit config file exists
    When the "github" event "team_add" is triggered:
      """json
      {
        "team": {
          "name": "ios"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    And the "github" event "team_add" is triggered:
      """json
      {
        "team": {
          "name": "ios"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then these actions should have fired:
      | action                                |
      | delete_default_labels_from_repository |
      | add_labels_to_new_repository          |

  Scenario: actions are skipped if ".hubbit.yml" does not opt-in to specific action
    Given I am testing the "add_lgtm_status_to_pr" action
    And the Hubbit config file contains:
      """yml
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 8,
        "pull_request": {
          "head": {
            "sha": "9b11ffd2f48b95cf5c51fd720ed95bd74f214f40"
          }
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_status_to_pr" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: exclusive actions are executed on opt-in
    Given I am testing the "add_lgtm_status_to_pr" action
    And the Hubbit config file contains:
      """yml
      opt-in:
      - add_lgtm_status_to_pr
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 8,
        "pull_request": {
          "head": {
            "sha": "9b11ffd2f48b95cf5c51fd720ed95bd74f214f40"
          }
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_status_to_pr" should have fired
    And the status code should be "204"
