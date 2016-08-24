Feature: mention_relevant_pr_reviewers
  @vcr
  Scenario: Trigger action when a relevant reviewer was found
  When the "github" event "pull_request" is triggered:
    """json
    {
      "action": "opened",
      "number": 14,
      "repository": {
        "full_name": "blendle/test",
        "owner": {
          "login": "blendle"
        }
      },
      "pull_request": {
        "state": "open",
        "user": {
          "login": "bartsimpson"
        },
        "head": {
          "sha": "aba46cfd00b020fb0b4b2300636f8743911d30f2"
        }
      },
      "sender": {
        "login": "bartsimpson"
      }
    }
    """
  Then the action "mention_relevant_pr_reviewers" should have fired
  And the status code should be "204"

  @vcr
  Scenario: Skip action when no relevant reviewer was found
  When the "github" event "pull_request" is triggered:
    """json
    {
      "action": "opened",
      "number": 14,
      "repository": {
        "full_name": "blendle/test",
        "owner": {
          "login": "blendle"
        }
      },
      "pull_request": {
        "state": "open",
        "user": {
          "login": "JeanMertz"
        },
        "head": {
          "sha": "aba46cfd00b020fb0b4b2300636f8743911d30f2"
        }
      },
      "sender": {
        "login": "JeanMertz"
      }
    }
    """
  Then the action "mention_relevant_pr_reviewers" should not have fired
  And the status code should be "204"

  @vcr
  Scenario: Assign reviewers to a PR when enabled in Hubbit config
    Given the Hubbit config file contains:
      """yml
      mention_relevant_pr_reviewers:
        assign_reviewers: true
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 14,
        "repository": {
          "full_name": "blendle/test",
          "owner": {
            "login": "blendle"
          }
        },
        "pull_request": {
          "state": "open",
          "user": {
            "login": "bartsimpson"
          },
          "head": {
            "sha": "aba46cfd00b020fb0b4b2300636f8743911d30f2"
          }
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "mention_relevant_pr_reviewers" should have fired
    And the status code should be "204"
