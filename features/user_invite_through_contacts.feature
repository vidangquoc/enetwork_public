@javascript @use_external_api
Feature: invite friends
  In order to communicate with more people on enetwork
  As a user
  I want to invite my friends   
  
  @happy    
  Scenario Outline: invite friends by choosing email addresses from mail box's contact list
    Given I have signed in
    And My registered "<email_address>" is from a supported email service "<provider>"
    And I have some emails in my contact list
    When I visit invite friend page
    Then I'm redirected to my email service provider's login page    
    Given I fill in login form with my email and "<password>"
    And I confirm the login
    And I give permission to get my contacts
    Then I'm redirected back to enetwork
    And I see checkboxes for me to choose the email addresses    
    Given I choose an email address
    And I confirm the invitations
    Then I'm redirected to home page
    And I see a message telling me that invitations has been sent
    And an invitation email is sent to the email address I chose
    And the email contains link to enetwork
    
    Examples:
      |email_address                     |provider    |password                 |
      |hocthuoclongtienganh@gmail.com    |gmail       |vidaica.vidaica                |
      #|hocthuoclongtienganh@yahoo.com    |yahoo       |noisehead                |
  
  
  Scenario Outline: empty contact list
    Given I have signed in
    And My registered "<email_address>" is from a supported email service "<provider>"
    And I have no emails in my contact list
    When I visit invite friend page
    Then I'm redirected to my email service provider's login page    
    Given I fill in login form with my email and "<password>"
    And I confirm the login
    And I give permission to get my contacts    
    Then I'm redirected back to direct inviting page   
    
    Examples:
      |email_address                          |provider    |password                 |
      |hocthuoclongtienganhempty@gmail.com    |gmail       |noisehead                |
      |hocthuoclongtienganhempty@yahoo.com    |yahoo       |noisehead                |
  
 
  Scenario: invite people that have been registered    
    Given I have chosen some emails of some people from my email contact list to invite
    But Some of them have already registered
    When I confirm the invitations
    Then Those registered people become my friends on enetwork
    And Invitation emails are only sent to people who have not registed
  
  
  Scenario: emails of friends are not shown on available email list
    Given Some of my friends have emails on my email contact list
    When I visit invite friend page and provide account information for email service provider
    Then I don't see emails of my friends on available email list
  
  
  Scenario: when an invited friend signs up he is added as my friend on enetwork
    Given I invited a friend through and invitation email    
    And my friend opens the email and clicks the link to enetwork    
    Then he is lead to enetwork home page
    Given he visit the registration page
    And he registers with all valid information
    Then his account is created  
    Given he opens his confirmation email and clicks on confirmation link
    Then his account is activated
    And he becomes my friend on enetwork
    
    
  
  
  
    