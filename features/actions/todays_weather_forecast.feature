Feature: todays_weather_forecast
  @vcr
  Scenario: Trigger action when "cron.weekday_0800" event is triggered
    Given time is frozen at "23/11/2015 08:00"
    When the "cron" event "weekday_0800" is triggered
    Then the slack notification containing body "weather" has fired in "developers"
    And the slack notification containing body "xkcd" has not fired in "developers"
    And the action "todays_weather_forecast" should have fired
    And the status code should be "204"

  @vcr
  Scenario: Show "xkcd" message on specific days
    Given time is frozen at "11/04/2016 08:00"
    When the "cron" event "weekday_0800" is triggered
    Then the slack notification containing body "xkcd" has fired in "developers"
    And the action "todays_weather_forecast" should have fired
    And the status code should be "204"
