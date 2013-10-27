class InvitationsController < ApplicationController
        
  def start
    
    email_importer = Invitation.get_email_importer(current_user.email)    
    if email_importer.nil?
      redirect_to new_invitation_path  
    else
      redirect_to "/contacts/#{email_importer}"
    end
        
  end
  
  def new
           
    @contacts = request.env['omnicontacts.contacts']
    #@contacts = [
    #              {:name => 'Vi Dang', :email => 'laogia@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},                  
    #              {:name => 'Cam Bui', :email => 'cambui@gia.com'},
    #              {:name => 'Lam Dang', :email => 'danglam@gia.com'},
    #              {:name => 'Cuong Dang', :email => 'cuongdang@gia.com'},
    #              {:name => 'Vi Dang', :email => 'dangquocvi@gmail.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'},
    #              {:name => 'Hoai Dang', :email => 'hoaima@gia.com'}
    #            ]
    
    if( @contacts.any? )    
      @contacts = Hash[ (1..@contacts.length).to_a.zip @contacts.collect{ |contact| contact[:email] } ]
      store_contacts_to_session(@contacts)
    else
      redirect_to direct_invite_path      
    end
                 
  end
  
  def create            
    selected_emails = get_contacts_from_session.map { |key, email| email if params[:flags][key.to_s] == '1' }.compact        
    send_invitations_to selected_emails
    redirect_to root_path
  end
  
  def direct_invite
    if request.post?
      
      flash_email_addresses_required and return if invited_emails_blank?
       
      send_invitations_to valid_emails
      
      if no_invalid_emails?
        flash_invitations_sent
        redirect_to root_path
      else
        @invalid_emails = invalid_emails
        flash_invalid_email_addresses
      end
      
    end
  end
    
  
  private
  
  def flash_invitations_sent
    flash[:info] = wrap_message_with_tag(t('invitations.direct_invite.invitations_sent'), 'span', 'invitations_sent')
  end
  
  def flash_invalid_email_addresses
    flash[:error] = wrap_message_with_tag(t('invitations.direct_invite.invalid_email_addresses'), 'span', 'invalid_email_addresses')
  end
  
  def flash_email_addresses_required
    flash.now[:error] = wrap_message_with_tag(t('invitations.direct_invite.email_addresses_required'), 'span', 'email_addresses_required')
  end
  
  def invited_emails_blank?
    params[:invited_emails].blank?
  end  
  
  def no_invalid_emails?
    not invalid_emails.any?
  end
  
  def valid_emails
    Invitation.get_valid_emails( params[:invited_emails] )
  end
  
  def invalid_emails
    Invitation.get_invalid_emails( params[:invited_emails] )
  end
  
  def send_invitations_to(emails)
    current_user.invitations.create! emails.map {|email| {:receiver_email => email} }
  end  
  
  def store_contacts_to_session(contacts)    
    session["contacts"] = contacts
  end
  
  def get_contacts_from_session
    session["contacts"] || nil
  end
  
end