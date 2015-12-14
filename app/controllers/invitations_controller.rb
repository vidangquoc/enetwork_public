class InvitationsController < ApplicationController
        
  def importer
    render json: {importer: Invitation.get_email_importer(current_user.email)}
  end
  
  def importer_callback
                 
    contact_emails          = request.env['omnicontacts.contacts'].collect{ |contact| contact[:email] }
    friend_emails           = current_user.pick_out_emails_of_friends( contact_emails )
    available_emails        = Invitation.exclude_invalid_emails(contact_emails - friend_emails)
    available_good_emails   = Invitation.pick_out_good_emails(available_emails)
    @available_good_emails_hash  = Hash[ (1..available_good_emails.length).to_a.zip available_good_emails ]
          
    if( @available_good_emails_hash.any? )
      store_available_good_emails_to_session(@available_good_emails_hash)
      redirect_to '#invite_friends_confirmation'
    else
      clear_available_good_emails_from_session
      redirect_to '#invite_friends_directly'
    end
                 
  end
  
  def stored_emails
    render json: get_available_good_emails_from_session.map{|key, email| {email: email} }
  end  
  
  def send_invitations   
    send_invitations_to params[:emails] if params[:emails].any?
    render json: {message: t('invitations.direct_invite.invitations_sent')}
  end
  
  def send_direct_invitations
    
    if params[:invited_emails].to_s.strip.blank?
      render json: {message: t('invitations.direct_invite.email_addresses_required')}, status: :unprocessable_entity
      return
    end
    
    invited_emails = Invitation.parse_emails(params[:invited_emails].to_s )
    
    valid_emails = Invitation.exclude_invalid_emails( invited_emails )
    
    invalid_emails = invited_emails - valid_emails
    
    send_invitations_to valid_emails
    
    message = invalid_emails.any? ? t('invitations.direct_invite.invalid_email_addresses') : t('invitations.direct_invite.invitations_sent')
    
    render json: {message: message, invalid_emails: invalid_emails}
    
  end
  
  def get_contacts_fail
    AppLog.create log_type: 'GetContactsFailure', content: "Message: #{params[:error_message]}, Importer: #{params[:importer]}"
    clear_available_good_emails_from_session
    redirect_to '#invite_friends_directly'
  end
    
  private
  
  def send_invitations_to(emails)   
    current_user.send_invitations_to(emails)
  end  
  
  def store_available_good_emails_to_session(contacts)    
    session["contacts"] = contacts
  end
  
  def get_available_good_emails_from_session
    session["contacts"] || []
  end
  
  def clear_available_good_emails_from_session
    session["contacts"] = nil
  end
  
end