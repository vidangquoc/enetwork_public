Feature: test pre-condition
  In order to encorage learners to study more careffuly before taking tests
  As the product ower
  I want learners to meet pre-conditions before taking a test
  
  Background:
    Given I have decided to take test
  
  @dev
  Scenario: user have not taken the test
    Given I have not taken the test
    When I access pre-condition test page
    Then I see a message telling me that if I failed the test I would not be able to re-take it after 30 days
    And I have chance to proceed to the next step
    And I have chance to cancel the process
          
  Scenario: user failed the test more than 30 days ago
    Given I failed the test 30 days ago or more
    When I access pre-condition test page
    Then I see a message telling me that if I failed the test I would not be able to re-take it after 30 days
    And I have chance to proceed to the next step
    And I have chance to cancel the process
        
  Scenario: user have failed the test less than 30 days
    Given I have failed the test less than 30 days ago
    When I access pre-condition test page
    Then I see a message telling me that I am not able to take the test
    And I see the days left after which I will be able to re-take the test
    And I have chance to cancel the process