Given(/^I have signed in$/) do
  @me = FactoryGirl.create :user
  signin @me  
end
Given(/^My registered "(.*?)" is from a supported email service "(.*?)"/) do |email_address, provider|
  @provider = provider
  @me.update_attribute(:email, email_address)
end
And(/^I have some emails in my contact list$/) do
  @contacts = if @provider == 'gmail'
                ['hocthuoclongtienganh@yahoo.com','hocthuoclongtienganh2@yahoo.com']
              else
                ['hocthuoclongtienganh@gmail.com','hocthuoclongtienganh2@gmail.com']              
              end
end
When(/^I visit invite friend page$/) do
  visit invite_path
end
Then(/^I'm redirected to my email service provider's login page$/) do   
  current_url.should include( @provider == 'gmail' ? 'google' : 'yahoo' )  
end
Given(/^I fill in login form with my email and "(.*?)"$/) do |password|
  
  if @provider == 'gmail'
    fillin 'Email', @me.email
    fillin 'Passwd', password
  else
    fillin 'username', @me.email
    fillin 'passwd', password
  end
  
end
Given(/^I confirm the login$/) do
  click ( @provider == 'gmail' ? 'signIn' : '.save' )   
end
Then(/^I give permission to get my contacts$/) do
  if @provider == 'gmail'
    click 'submit_approve_access' if page.has_css?('#submit_approve_access')
  else
    sleep 5 # wait for the page to fully loaded
    click 'agree' if page.has_css?('#agree')
  end
end
Then(/^I'm redirected back to enetwork$/) do   
  current_path.should == contacts_callback_path(:importer => @provider)  
end
Then(/^I see checkboxes for me to choose the email addresses$/) do 
  @contacts.each do |email|
    has_tag_with_text('label', email)
  end     
end
Given(/^I choose an email address$/) do
  @choosen_email = @contacts[0]  
  @contacts.each do |email|
    find_tag_with_attributes('input', :data_value => email).click # click to uncheck
  end
  find_tag_with_attributes('input', :data_value => @choosen_email).click  # click to check again
end
Given(/^I confirm the invitations$/) do
  click "send_invitations"
end
Then(/^an invitation email is sent to the email address I chose$/) do
  ActionMailer::Base.deliveries.count.should == 1
  open_last_email  
  current_email.should deliver_to(@choosen_email)
end
Then(/^the email contains link to enetwork$/) do
  current_email.should have_body_text(root_path)
end


Given(/^I have no emails in my contact list$/) do
  #no code here, just ensure that the given email has an empty contact list
end
Then(/^I'm redirected back to direct inviting page$/) do
  current_path.should == direct_invite_path
end
#Then(/^I see a message telling me that there is no contact in my contact list$/) do  
#  has_tag_with_id("span","no_contacts_message") 
#end


Given(/^I invited a friend through and invitation email$/) do
  @me = FactoryGirl.create :user
  @friend = FactoryGirl.build :user, :email => "friend@abc.com", :nickname => "myfriend"
  @me.invitations.create! :receiver_email => @friend.email
end
Given(/^my friend opens the email and clicks the link to enetwork$/) do
  open_last_email
  click_email_link_matching(/#{root_path}/)
end
Then(/^he is lead to enetwork home page$/) do
  current_path.should == root_path
end
Given(/^he fills in registration form with all valid information$/) do  
  fill_in_signup_form(@friend)
end
Given(/^he submits the signup form$/) do  
  click 'create_user'
end
Then(/^his account is created$/) do
  User.last.email.should == @friend.email
end
Given(/^he opens his confirmation email and clicks on confirmation link$/) do
  open_last_email
  click_email_link_matching(/#{confirm_registration_path}/)
end
Then(/^his account is activated$/) do
  @friend_saved = User.find_by_email(@friend.email)
  @friend_saved.is_status_active?.should be_true  
end
Then(/^he becomes my friend on enetwork$/) do    
  @friend_saved.should be_friend_with(@me)
  @me.should be_friend_with(@friend_saved)
end


Given(/^I visit direct inviting page$/) do
  visit direct_invite_path
end
Given(/^I enter several email addresses$/) do
  @first_mail = 'abc@abc.com'
  @second_mail = 'abc@abc.com'
  fillin 'invited_emails', "#{@first_mail}\n#{@second_mail}"
end
Given(/^I click the button to invite friends$/) do
  click 'invite_friends'
end
#-> I'm redirected to home page
Then(/^I'm redirected to home page$/) do
  current_path.should == root_path
end
Then (/^I see a message telling me that invitations has been sent$/) do
  has_tag_with_id("span", "invitations_sent")
end
Then(/^invitation emails is sent to the email addresses I entered$/) do
  ActionMailer::Base.deliveries.count.should be_equal(2)
end
Then(/^the emails contain link to enetwork$/) do
  open_last_email
  current_email.should have_body_text(/https?:\/\/#{CONSTANTS['domain']}/)
end


Given(/^I let the textbox for entering email addresses empty$/) do
  fillin 'invited_emails', ''
end
#-> I click the button to invite friends
Then(/^I should see a messaging telling me that I should enter email addresses$/) do
  has_tag_with_id("span", "email_addresses_required")
end


Given(/^I enter some valid email addresses and some invalid email addresses$/) do
  @valid_email1, @valid_email2 = 'abc@abc.com', 'abc@abc.com.vn'
  @invalid_email1, @invalid_email2 = 'abc@abc@com', 'abc@abc;com'
  fillin 'invited_emails', [@valid_email1, @valid_email2, @invalid_email1, @invalid_email2].join("\n")  
end
#-> I click the button to invite friends
Then(/^only valid email addresses receive invitation emails$/) do
  ActionMailer::Base.deliveries.count.should == 2
  find_email(@valid_email1).should_not be_nil
  find_email(@valid_email2).should_not be_nil  
end
Then(/^I see a message telling me that some email addresses are invalid$/) do
  has_tag_with_id("span", "invalid_email_addresses")
end
Then(/^invalid email addresses are presented in the textbox$/) do
  find_tag_with_attributes("textarea",id: "invited_emails").value.should == [@invalid_email1, @invalid_email2].join("\n")
end
