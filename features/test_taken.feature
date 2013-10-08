Feature: user takes test
  In order to proceed to the next level to see more studying material
  As an english learner
  I want to take test
  
  Background:
    Given I'm ready to take test
  
 
  Scenario Outline: test passes
    When I access the test page
    And I answer "<70% or more>" of the questions corectly and submit the test
    Then I'm advanced to the next level
    
    Examples:
      |70% or more|
      |70         |
      |85         |
      |100        |
  
 
  Scenario Outline: test fails
    When I access the test page
    And I answer "<less than 70%>" of the questions corectly and submit the test
    Then I'm told that I has failed the test
    
    Examples:
      |less than 70%|
      |69           |
      |40           |
      |0            |
     
  
  Scenario: current level is the first level
    Given My current level is the first level
    When I access the test page
    Then I see my test with 50 questions, all from current level
  
  
  Scenario: current level is the second level
    Given My current level is the second level
    When I access the test page 
    Then I see my test with 50 questions, 50% from current level, the others from the first level   
  
  
  Scenario Outline: current level is the third level and above
    Given My current level is "<the third level and above>" 
    When I access the test page 
    Then I see my test with 50 questions, 30% from current level, the others from previous levels
    
    Examples:
    
      |the third level and above|
      |3                        |
      |4                        |
      |5                        |
    
  @dev 
  Scenario: all questions must be answered
    When I access the test page
    And I left some questions unanswered
    And I submit the test
    Then I should be told that I need to answer all the questions
  
  @dev    
  Scenario: test is marked as finished
    When I access the test page
    And I answer all the questions
    And I submit the test
    Then The test is marked as finished  
  
         