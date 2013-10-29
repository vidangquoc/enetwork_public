Feature: lessons listing
  In order to have an overview of my current studying material
  As an english learner
  I want to view lessons according to my current level
  
#  @dev
#  Scenario: lessons from current level and previous levels are listed
#    Given I visit lesson listing page
#    Then I see a list of lessons of my current level and previous levels
#    And The lessons are sorted by the order of their levels
#

  
  Scenario: all active lessons are listed
    Given I visit lesson listing page    
    Then I see a list of all active lessons
    
  Scenario: lessons are grouped into their levels
    Given I visit lesson listing page    
    Then I see lessons are grouped into their corresponding levels
    And The lessons are sorted ascendingly according to their positions
    And The levels are also sorted ascendingly according to their positions  

    
 