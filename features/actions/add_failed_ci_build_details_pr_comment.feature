Feature: add_failed_ci_build_details_pr_comment
  Scenario: Trigger action when jenkins notifies hubbit
    When the "generic" event "jenkins_build_status" is triggered:
      """json
      {
        "build_id": "11",
        "build_url": "https://ci.blendle.io/job/blendle/job/blendle-trending-android/job/PR-3728/11/",
        "build_result": "FAILURE",
        "build_number": "11",
        "job_name": "blendle/blendle-trending-android/PR-3728"
      }
      """
    And the action "add_failed_ci_build_details_pr_comment" should have fired
    And the status code should be "204"
