@javascript
Feature: Points review in Vietnamease to English mode
  In order to better memorize points in English form
  As an english learner
  I want to review learning points in Vietnamease to English mode
  
  
  Background:
    Given I am on point review page
    And I choose Normal as learning method
    And I choose Vietnamease to English as review mode    
    And I get 10 points for review
    
  
  Scenario: first point is shown on screen
    * I see meaning of the first point shown on display screen
    But I don't hear sound of the first point
  
    
  Scenario: see next point
    When I click to see next point
    Then I see meaning of the next point shown on display screen and highlighted on point list
    But I don't hear sound of the next point
        
 
  Scenario: see previous point
    Given I am in the midle of the point list
    When I move back to the previous point
    Then I see meaning of the previous point shown on display screen and highlighted on point list
    But I don't hear sound of the previous point
  
 
  Scenario: get reminding for current point
    When I get reminding for the current point
    Then Content of the current point is shown as title of reminding box
    And Meaning of the current point is shown as content of reminding box  
  
 
  Scenario: show example when getting reminding
    When I get reminding for the current point    
    Then Content of the main example of the point is shown on display screen
    
  
  Scenario: hearing sound
    When I click to hear sound of current point
    Then I hear sound of the current point
    When I confirm that I have finished reviewing
    And I am considered to get reminding on the current point
  
  
  Scenario: switch review mode
    When I switch review mode to "English to Vietnamease"
    Then Conten of points is displayed on point list
    And Conten of points is displayed on point screen
    
  
  Scenario: switch learning method
    Given I switch learning method to By Example
    Then Meaning of the main examples of the points are shown on point list
    And Meaning of the main example of the current point is shown on display screen    
    
  
  