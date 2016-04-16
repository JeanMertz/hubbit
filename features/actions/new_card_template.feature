Feature: new_card_template
  @vcr
  Scenario: Trigger action when a new card is created
    When the "trello" event "create_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test",
              "id": "5710a96c6f3dcbddd31d6ae8"
            },
            "card": {
              "shortLink": "fC2WIL45",
              "idShort": 14,
              "name": "test",
              "id": "5711e32f5c34aa782c9804e2"
            }
          },
          "type": "createCard"
        }
      }
      """
    Then the action "new_card_template" should have fired
    And the status code should be "204"
