Feature: mention_trello_card_in_issues
  @vcr
  Scenario: Add Github comment when Trello comment is created with a reference to a Github issue
    When the "trello" event "comment_card" is triggered:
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
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "text": "see implementation at: https://github.com/blendle/test/issues/9."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skips when the Github link is already referenced
    When the "trello" event "comment_card" is triggered:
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
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "text": "in case you missed it, here's the link again: https://github.com/blendle/test/issues/9."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when mentioning a pull instead of issue
    When the "trello" event "comment_card" is triggered:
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
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "text": "Here's the PR: https://github.com/blendle/test/pull/10"
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when adding item to checklist
    When the "trello" event "create_check_item" is triggered:
      """json
      {
        "action": {
          "data": {
            "checkItem": {
              "state": "incomplete",
              "name": "https://github.com/blendle/test/issues/9",
              "id": "571359caa1b03cd79142aaba"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test",
              "id": "5710a96c6f3dcbddd31d6ae8"
            }
          },
          "type": "createCheckItem"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when the card's description is updated
    When the "trello" event "update_card" is triggered:
      """json
      {
        "action": {
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test",
              "id": "5710a96c6f3dcbddd31d6ae8"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12",
              "desc": "here it is: https://github.com/blendle/test/issues/9."
            },
            "old": {
              "desc": "not implemented yet"
            }
          },
          "type": "updateCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when an comment is updated
    When the "trello" event "update_comment" is triggered:
      """json
      {
        "action": {
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test",
              "id": "5710a96c6f3dcbddd31d6ae8"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "old": {
              "text": "hello"
            },
            "action": {
              "text": "https://github.com/blendle/test/issues/9\n\nor this one...",
              "id": "571359746cdf9a1991c9518a"
            }
          },
          "type": "updateComment"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when a checklist item is updated
    When the "trello" event "update_check_item" is triggered:
      """json
      {
        "action": {
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test",
              "id": "5710a96c6f3dcbddd31d6ae8"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "idShort": 22,
              "name": "hello!",
              "id": "5713594d2757f757274e3b12"
            },
            "old": {
              "name": "https://github.com/blendle/test/issues/9"
            },
            "checkItem": {
              "state": "incomplete",
              "id": "571359caa1b03cd79142aaba",
              "name": "https://github.com/blendle/test/issues/9 hello!"
            }
          },
          "type": "updateCheckItem"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"
