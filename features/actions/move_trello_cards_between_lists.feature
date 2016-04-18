Feature: move_trello_cards_between_lists
  @vcr
  Scenario: Move Trello cards from one list to another
    When the "cron" event "hourly_0200" is triggered
    Then the action "move_trello_cards_between_lists" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skips action when no time match
    When the "cron" event "hourly_0300" is triggered
    Then the action "move_trello_cards_between_lists" should not have fired
    And the status code should be "204"
