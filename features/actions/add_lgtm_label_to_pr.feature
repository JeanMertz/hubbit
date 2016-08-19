Feature: add_lgtm_label_to_pr
  @vcr
  Scenario: Trigger action when lgtm comment is made, and no lgtm label exists yet
    When the "github" event "issue_comment" is triggered:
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

  Scenario: Skip action when lgtm comment is made, and lgtm label already exists
    When the "github" event "issue_comment" is triggered:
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

  @vcr
  Scenario: Trigger action when lgtm comment is made, and matches required lgtm count
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        count: 2
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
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
  Scenario: Trigger action when lgtm comment is made, and matches custom lgtm type
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        types:
          - nope!
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
        },
        "comment": {
          "body": "nope!"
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
  Scenario: Trigger action when both random and lgtm comment is made by same person
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        count: 2
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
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
  Scenario: Trigger action when an :+1: emoji comment is made, and no lgtm label exists yet
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
        },
        "comment": {
          "body": "👍"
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
  Scenario: Count +1 "reaction" as lgtm comment
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        count: 2
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 11,
          "labels": []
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

  @vcr
  Scenario: Count reactions on pull action
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "updated",
        "pull_request": {
          "number": 11,
          "labels": []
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
    Then the action "add_lgtm_label_to_pr" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action when required lgtm comment from core-contributor is present
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        core-contributors:
        - JeanMertz
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
        },
        "comment": {
          "body": "lgtm"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "JeanMertz"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when required lgtm comment from core-contributor is missing
    Given the Hubbit config file contains:
      """yml
      add_lgtm_label_to_pr:
        core-contributors:
        - BartSimpson
      """
    When the "github" event "issue_comment" is triggered:
      """json
      {
        "issue": {
          "number": 2,
          "labels": []
        },
        "comment": {
          "body": "lgtm"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "JeanMertz"
        }
      }
      """
    Then the action "add_lgtm_label_to_pr" should not have fired
    And the status code should be "204"
