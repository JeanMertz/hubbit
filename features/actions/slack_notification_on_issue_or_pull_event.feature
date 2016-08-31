Feature: slack_notification_on_issue_or_pull_event

  Scenario: Skip action without any configured channels
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 13,
        "pull_request": {
          "html_url": "https://github.com/blendle/test/pull/13"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the action "slack_notification_on_issue_or_pull_event" should not have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action for matching channel configuration
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
        - name: erik-test
          types:
          - issue
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 13,
        "pull_request": {
          "html_url": "https://github.com/blendle/test/pull/13"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    And the slack notification containing body "BartSimpson just opened" has fired in "jean-test"
    And the slack notification containing body "BartSimpson just opened" has not fired in "erik-test"
    And the action "slack_notification_on_issue_or_pull_event" should have fired
    And the status code should be "204"

  Scenario: Skip action without matching type
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          types:
          - issue
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 13,
        "pull_request": {
          "html_url": "https://github.com/blendle/test/pull/13"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    And the action "slack_notification_on_issue_or_pull_event" should not have fired
    And the status code should be "204"

  Scenario: Skip action without matching event
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          events:
          - closed
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 13,
        "pull_request": {
          "html_url": "https://github.com/blendle/test/pull/13"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    And the action "slack_notification_on_issue_or_pull_event" should not have fired
    And the status code should be "204"
