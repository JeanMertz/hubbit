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

  @vcr
  Scenario: Trigger action for succesful merged PR
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          types:
          - pull
          events:
          - closed
          - opened
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "closed",
        "number": 13,
        "pull_request": {
          "merged": true,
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
    And the slack notification containing body "BartSimpson just merged pull request" has fired in "jean-test"
    And the action "slack_notification_on_issue_or_pull_event" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Trigger action for a closed PR
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          types:
          - pull
          events:
          - closed
          - opened
      """
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "closed",
        "number": 13,
        "pull_request": {
          "merged": false,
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
    And the slack notification containing body "BartSimpson just closed pull request" has fired in "jean-test"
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

  @vcr
  Scenario: Correctly handle event options
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          types:
          - issue
          events:
          - name: labeled
            labels:
            - priority
      """
    When the "github" event "issues" is triggered:
      """json
      {
        "action": "labeled",
        "number": 13,
        "issue": {
          "html_url": "https://github.com/blendle/test/issues/11"
        },
        "label": {
          "name": "priority"
        },
        "repository": {
          "full_name": "blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    And the slack notification containing body "BartSimpson just added label `priority`" has fired in "jean-test"
    And the action "slack_notification_on_issue_or_pull_event" should have fired
    And the status code should be "204"

  Scenario: Skip when label does not match
    Given the Hubbit config file contains:
      """yml
      slack_notification_on_issue_or_pull_event:
        channels:
        - name: jean-test
          types:
          - issue
          events:
          - name: labeled
            labels:
            - priority
      """
    When the "github" event "issues" is triggered:
      """json
      {
        "action": "labeled",
        "number": 13,
        "issue": {
          "html_url": "https://github.com/blendle/test/issues/11"
        },
        "label": {
          "name": "not-important"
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
