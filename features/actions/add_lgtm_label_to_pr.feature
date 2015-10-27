Feature: Add LGTM Label To PR
  Background:
    Given I am testing the "add_lgtm_label_to_pr" action

  @vcr
  Scenario: Trigger action when lgtm comment is made, and no lgtm label exists yet
    Given The event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": [
            { "name": "needs-rebase", "color": "red" }
          ]
        },
        "comment": {
          "body": "lgtm"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action when :+1: comment is made, and no lgtm label exists yet
    Given The event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": [
            { "name": "needs-rebase", "color": "red" }
          ]
        },
        "comment": {
          "body": ":+1:"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should have fired
    And the status code should be "204"

  Scenario: Skip action when lgtm comment is made, and lgtm label already exists
    Given The event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": [
            { "name": "lgtm", "color": "red" }
          ]
        },
        "comment": {
          "body": "lgtm"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should not have fired
    And the status code should be "204"

  Scenario: Skip action when no lgtm comment is made
    Given The event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2
        },
        "comment": {
          "body": "hello world!"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should not have fired
    And the status code should be "204"
