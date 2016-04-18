Feature: move_trello_cards_between_lists
  @vcr
  Scenario: Move Trello cards from one list to another
    When the "cron" event "daily_0200" is triggered
    Then the action "move_trello_cards_between_lists" should have fired
    And the status code should be "204"
