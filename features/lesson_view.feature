Feature: view lesson content
  In order to see the content of a lesson
  As an english learner
  I want to view a lesson
    
  Scenario: view lesson content
    Given A lesson exists
    And I view the lesson
    Then I see content of the lesson
    And I see lists of points grouped in categories
    And Categories are sorted by their pre-defined positions in accending order
    And I can open the associated video of the lesson  