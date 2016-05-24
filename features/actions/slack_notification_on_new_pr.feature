Feature: slack_notification_on_new_pr

  @vcr
  Scenario: Trigger action when a new PR is opened
    When the "github" event "pull_request" is triggered:
      """json
      {
        "action": "opened",
        "number": 6,
        "pull_request": {
          "html_url": "https://github.com/baxterthehacker/public-repo/pull/6"
        },
        "repository": {
          "full_name": "blendle/test",
          "url": "https://api.github.com/repos/blendle/test"
        },
        "sender": {
          "login": "bartsimpson"
        }
      }
      """
    Then the following slack notification has fired in "erik-test":
      """
      From e9054c66fc6a3ad6680b6dc487a5ec31abd03a0e Mon Sep 17 00:00:00 2001
      From: Jean Mertz <jean@mertz.fm>
      Date: Sat, 31 Oct 2015 20:22:04 +0100
      Subject: [PATCH] Update README.md

      ---
       README.md | 2 +-
       1 file changed, 1 insertion(+), 1 deletion(-)

      diff --git a/README.md b/README.md
      index 9f7bba6..1298389 100644
      --- a/README.md
      +++ b/README.md
      @@ -1,3 +1,3 @@
       # test
       
      -Test repository for whatever you want, go nuts!
      +Test repository for whatever you want, go nuts!!
      """
    And the action "slack_notification_on_new_pr" should have fired
    And the status code should be "204"
