Feature: User sign in
  In order to encourage users to learn harder
  As the product owner
  I want users to see motivational information when they sign in
  
  Background:    
    Given I have singed in
    
  Scenario: see current level
    Then I see my current level
    And I see my next goal
    And I see a button for me to take test
    