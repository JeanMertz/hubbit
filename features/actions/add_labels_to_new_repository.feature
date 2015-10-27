Feature: Add Labels To New Repository
  Background:
    Given I am testing the "add_labels_to_new_repository" action
    And the "gh" client responds to "labels" with:
      """ruby
        [Struct.new(:name).new('wip')]
      """
    And the "gh" client may receive the "add_label" message

  Scenario: Trigger action as expected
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

  Scenario: Skip action when labels match
    Given the "gh" client responds to "labels" with:
      """ruby
        load 'actions/add_labels_to_new_repository.rb'
        Action::LABELS.keys.map { |k| Struct.new(:name).new(k) }
      """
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
