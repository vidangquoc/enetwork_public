class Invitation < ActiveRecord::Base
  
  belongs_to :sender, :foreign_key => :sender_id, :class_name => 'User'
  
  after_create :send_mail
    
  def self.get_email_importer(email)
    return 'gmail' if email =~ /@gmail(.\w+)+$/
    return 'yahoo' if email =~ /@yahoo(.\w+)+$/
    nil
  end
  
  def self.find_inviter_for_user(user)
    where(:receiver_email => user.email).first.sender rescue nil
  end
  
  def self.get_valid_emails(emails_string)    
    emails_string.strip.split(/\s*,\s*/).select{ |email| email =~ User::EMAIL_FORMAT }
  end
  
  def self.get_invalid_emails(emails_string)
    emails_string.strip.split(/\s*,\s*/).select{ |item| item !~ User::EMAIL_FORMAT }
  end
    
  def self.exclude_invalid_emails(emails)    
    emails.select{ |email| email =~ User::EMAIL_FORMAT }
  end
  
  private
  
  def send_mail
    InvitationMailer.delay.invite(self.sender, self.receiver_email)
  end   
  
end
