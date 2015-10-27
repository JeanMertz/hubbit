Feature: Add "size" label to PR
  Background:
    Given I am testing the "delete_default_labels_from_repository" action

  @vcr
  Scenario: Trigger action when team is added and default labels exist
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
    Then the action "delete_default_labels_from_repository" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when all default labels are removed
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
    Then the action "delete_default_labels_from_repository" should not have fired
    And the status code should be "204"
