Feature: Points review with an empty point bag
  In order to help a user better understands how reviewing function works
  As an product owner
  I want to let the user what he should do when he has an empty list
    
  Scenario: user has no points in his point bag
    Given I have no points in my point bag
    When I visit point review page
    Then I am notified that I should take a test first to have points in my point bag
    And I see a link to the page for taking test