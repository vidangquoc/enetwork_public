require 'spec_helper'

describe Invitation do
  describe 'methods' do
    
    describe 'get_email_importer' do
      it 'should return "gmail" for gmail accounts' do
        %w{ abc@gmail.com  abc.def@gmail.com  abc@gmail.com.vn  abc@gmail.vn }.each do |email_address|
          expect(Invitation.get_email_importer(email_address)).to eq 'gmail'
        end
      end
      it 'should return "yahoo" for yahoo mail accounts' do
        %w{ abc@yahoo.com  abc.def@yahoo.com  abc@yahoo.com.vn  abc@yahoo.vn }.each do |email_address|
          expect(Invitation.get_email_importer(email_address)).to eq 'yahoo'
        end
      end
      it 'should return nil for other mail accounts' do
        %w{ abc@hotmail.com  abc@abc.com  yahoo.com@abc.com  gmail.com@abc.com}.each do |email_address|
          expect(Invitation.get_email_importer(email_address)).to  be_nil
        end      
      end
    end
    
    describe 'find_inviter_for_user' do
      
      before :each do
        @user = FactoryGirl.create :user
      end
      
      it 'should return the sender if user has been invited' do
        sender = FactoryGirl.create :user, :email => 'sender@abc.com'
        sender.invitations.create(:receiver_email => @user.email)
        expect(Invitation.find_inviter_for_user(@user)).to eq sender
      end
      
      it 'should return nil if user has not been invited' do
        expect(Invitation.find_inviter_for_user(@user)).to be_nil
      end
      
    end
    
    describe 'methods for parsing emails' do
      
      before :each do
        @valid1, @valid2, @valid3 = 'abc@abc.com', 'ABC@abc.com', 'abc@abc.com.vn'
        @invalid1, @invalid2, @invalid3 = 'abc@abc', 'abc@abc@com', 'abc@abc;com'
        @emails_string = [
                         ' '  << @valid1   << ",   ",
                         " " << @valid2   << "  , ",
                         "   " << @invalid1 << "  ,  ",
                         "   " << @invalid2 << " ,  ",
                         "    " << @valid3   << ",  ",
                         "      "  << @invalid3 << ", "
                        ].join("")
      end
    
      describe 'get_valid_emails method' do               
                       
        it 'should return an array of valid emails' do                                 
          expect(Invitation.get_valid_emails(@emails_string)).to eq [@valid1, @valid2, @valid3]
        end
        
        it 'should return and empty array if there is no valid emails' do          
          expect(Invitation.get_valid_emails( [@invalid1, @invalid2, @invalid3].join(",") )).to eq []
          expect(Invitation.get_valid_emails('')).to eq []
        end
        
      end
      
      describe 'get_invalid_emails method' do
        
        it 'should return an array of invalid emails' do                         
          expect(Invitation.get_invalid_emails(@emails_string)).to eq [@invalid1, @invalid2, @invalid3]
        end
        
        it 'should return and empty array if there is no invalid emails' do          
          expect(Invitation.get_invalid_emails( [@valid1, @valid2, @valid3].join(",") )).to eq []
          expect(Invitation.get_invalid_emails('')).to eq []
        end
        
      end
      
      describe 'exclude_invalid_emails' do
        
        it 'should exclude invalid emails' do                                 
          expect(Invitation.exclude_invalid_emails([@valid1, @valid2, @valid3, @invalid1, @invalid2, @invalid3])).to eq [@valid1, @valid2, @valid3]
        end
        
      end
    
    end
    
  end
end
