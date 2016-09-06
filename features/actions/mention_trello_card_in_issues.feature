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
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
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
  Scenario: Skips when the Github link is already referenced in a comment
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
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
  Scenario: Skips when the Github link is already referenced in the original issue or PR description
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "in case you missed it, here's the link again: https://github.com/blendle/test/issues/11."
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
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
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
              "name": "https://github.com/blendle/test/issues/9"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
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
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!",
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
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "old": {
              "text": "hello"
            },
            "action": {
              "text": "https://github.com/blendle/test/issues/9\n\nor this one..."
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
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "old": {
              "name": "https://github.com/blendle/test/issues/9"
            },
            "checkItem": {
              "name": "https://github.com/blendle/test/issues/9 hello!"
            }
          },
          "type": "updateCheckItem"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when mentioning an issue comment
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "Here's the issue comment: https://github.com/blendle/test/issues/9#issuecomment-211006078"
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Works when adding a GitHub attachment
    When the "trello" event "add_attachment_to_card" is triggered:
      """json
      {
        "action": {
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "attachment": {
              "url": "https://github.com/blendle/test/issues/9",
              "name": "https://github.com/blendle/test/issues/9",
              "id": "57c74f502785a3ed66e220f5"
            }
          },
          "type": "addAttachmentToCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skips action when no Hubbit configuration exists in GitHub repository
    Given the Hubbit config file does not exist
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "see implementation at: https://github.com/blendle/test/pull/12."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Triggers when configured issue type matches current issue type
    Given the Hubbit config file contains:
      """yml
      mention_trello_card_in_issues:
        types:
        - pull
      """
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "see implementation at: https://github.com/blendle/test/pull/12."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when issue type is issue and only PR type allowed
    Given the Hubbit config file contains:
      """yml
      mention_trello_card_in_issues:
        types:
        - pull
      """
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "see implementation at: https://github.com/blendle/test/issues/9."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Skip action when issue type is PR and only issue type allowed
    Given the Hubbit config file contains:
      """yml
      mention_trello_card_in_issues:
        types:
        - issue
      """
    When the "trello" event "comment_card" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "toTUaPXD",
              "name": "test"
            },
            "card": {
              "shortLink": "Wl0uuQPS",
              "name": "hello!"
            },
            "text": "see implementation at: https://github.com/blendle/test/pull/14."
          },
          "type": "commentCard"
        }
      }
      """
    Then the action "mention_trello_card_in_issues" should not have fired
    And the status code should be "204"
