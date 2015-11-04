Feature: todays_weather_forecast
  Background:
    Given time is frozen at 24/11/2015 09:00

  @vcr
  Scenario: Trigger action when "cron.weekday_0800" event is triggered
    Given the "cron" event "weekday_0800" is triggered
    Then the action "todays_weather_forecast" should have fired
    And the status code should be "204"
