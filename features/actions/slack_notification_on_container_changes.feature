Feature: slack_notification_on_container_changes
  Scenario: Trigger action when a container is stopped
    When the "container" event "start" is triggered:
      """json
      {
        "id": "542aaf75fe10395cb4a0602d1176ca3d0ade94ffc9c5ec4fad300f78a6da5d38",
        "from": "quay.io/blendle/bnlt:latest",
        "time": "1454022086"
      }
      """
    Then the slack notification containing body "start" has fired in "inteam"
    And the action "slack_notification_on_container_changes" should have fired
    And the status code should be "204"
