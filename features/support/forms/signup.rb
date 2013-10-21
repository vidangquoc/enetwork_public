module SignupForm  
  
  def submit_signup (details, overides={})
           
    visit signup_path
    
    fields = {
      :user_email  => details.email,
      :user_nickname => details.nickname,
      :user_password => details.password,
      :user_password_confirmation => details.password,
      :user_gender => [:choose, details.gender],
      :create_user => :click
    }
       
    submit_form(fields, overides)
    
  end 
   
end

World SignupForm