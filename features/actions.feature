Feature: every action should be committed in a correct way
  Scenario: test action correctness
    Then for each action, a feature file exists
    And actions are named in snake_case
    And non-Ruby files are not allowed as actions
