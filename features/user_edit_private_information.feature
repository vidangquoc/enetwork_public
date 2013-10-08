#Feature: invite friends
#  In order to be shown more clearly on enetwork
#  As a user
#  I want to update my private information
  
#  Background:
#    Given I have signed in
#    And I visit private information update page    
  
#  @dev
#  Scenario: Email field and Nickname field is disabled
#    Then I should see that Email field and Nickname field is disabled
    
#  @happy     
#  Scenario: all information valid
#    Given I provide the private information update form with all valid information
#    And I submit the private information update form
#    Then I should see a message telling me that information has been updated
    
           
#  Scenario: plank first name
#    Given I provide the private information update form with all valid information
#    Then I make First Name empty
#    And I submit the private information update form
#    Then I should see a message telling me that First Name is required
  
  
#  Scenario: blank middle name
#    Given I provide the private information update form with all valid information
#    Then I make Middle Name empty    
#    And I submit the private information update form
#    Then I should see a message telling me that information has been updated
  
  
#  Scenario: blank last name
#    Given I provide the private information update form with all valid information
#    And I make Last Name empty      
#    And I submit the private information update form
#    Then I should see a message telling me that Last Name is required
  
  
#  Scenario: invalid birthday
#    Given I provide the private information update form with all valid information
#    And I provide Birthday with an invalid day
#    Then I should see a message telling me that Birthday is invalid
    
    
    