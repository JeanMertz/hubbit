Feature: Add Labels To New Repository
  Background:
    Given I am testing the "add_labels_to_new_repository" action

  @vcr
  Scenario: Trigger action when all labels are missing
    Given The event "team_add" is triggered:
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
    Then the action "add_labels_to_new_repository" should have fired
    And the status code should be "204"

    @vcr
    Scenario: Trigger action when partially missing labels
      Given The event "team_add" is triggered:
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
      Then the action "add_labels_to_new_repository" should have fired
      And the status code should be "204"

  Scenario: Skip action for "services" team
    Given The event "team_add" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
        "team": {
          "name": "services"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "add_labels_to_new_repository" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when labels match
    Given The event "team_add" is triggered:
      """json
      {
        "action": "opened",
        "number": 1,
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
    Then the action "add_labels_to_new_repository" should not have fired
    And the status code should be "204"
