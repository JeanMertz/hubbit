Feature: add_lgtm_status_to_pr
  Background: opted-in to action
    Given the Hubbit config file contains:
      """yml
      opt-in:
      - add_lgtm_status_to_pr
      """

  @vcr
  Scenario: Create pending status when Pull is created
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

  @vcr
  Scenario: Create success status when Pull has lgtm label
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "labeled",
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

  @vcr
  Scenario: Set status back to pending when lgtm label is removed
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "unlabeled",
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
