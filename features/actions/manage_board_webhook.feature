Feature: manage_board_webhook
  @vcr
  # to re-record this step, you have to point the created webhook to a locally
  # running instance of Hubbit. This is required because Trello verifies webhook
  # endpoints and expects a `200` return value.
  #
  #   * run Hubbit locally: script/server
  #   * change manage_board_webhook.rb's `callback_url` to point to your
  #     local machine: http://YOUR_PUBLIC_IP:9292/events/trello
  #
  Scenario: Create board webhook when Hubbit is added to a Trello board
    When the "trello" event "add_member_to_board" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "NDC1ZI9v",
              "name": "test 2",
              "id": "57121c8985f01b7002a6b3e6"
            },
            "idMemberAdded": "5710a91e45e087dad3d8cb41",
            "memberType": "normal"
          },
          "type": "addMemberToBoard"
        }
      }
      """
    Then the action "manage_board_webhook" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Remove board webhook when Hubbit is removed to a Trello board
    When the "trello" event "remove_member_from_board" is triggered:
      """json
      {
        "action": {
          "idMemberCreator": "547e24f41d79a45fd2e57cfa",
          "data": {
            "board": {
              "shortLink": "NDC1ZI9v",
              "name": "test 2",
              "id": "57121c8985f01b7002a6b3e6"
            },
            "deactivated": false,
            "idMember": "5710a91e45e087dad3d8cb41"
          },
          "type": "removeMemberFromBoard"
        }
      }
      """
    Then the action "manage_board_webhook" should have fired
    And the status code should be "204"
