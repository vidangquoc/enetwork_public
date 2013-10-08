#encoding: utf-8

require_relative '../spec_helper'

describe User do  
        
  describe 'validations' do
    
    subject {FactoryGirl.build :user}
                             
    it 'should create a new instance given valid attributes' do
      FactoryGirl.create(:user)
    end
           
    describe 'email' do
      
      it { should validate_presence_of(:email) }
      
      it 'should accept valid emails' do
        for valid_email in %w{  user@foo.com  THE_USER@foo.bar.org  first.last@foo.jp  } do
          should allow_value( valid_email ).for(:email)  
        end
      end
      
      it 'should not accept invalid email' do
        for invalid_email in %w{  user@foo,com  user_at_foo.org  example.user@foo. } do
          should_not allow_value(invalid_email).for :email
        end
      end
      
      it 'should reject duplicate emails' do        
        FactoryGirl.create(:user)
        should validate_uniqueness_of(:email).case_insensitive
      end
      
    end
        
    describe 'nickname' do
      
      it { should validate_presence_of :nickname }
      
      it { should ensure_length_of(:nickname).is_at_least(3).is_at_most(30) }           
      
      it 'should accept characters in {A->Z, a->z, 0->9}' do
        for valid_nickname in %w{ ABCDEFGHIJKLMNOPKRSTUVWXYZ abcdefghijklmnopkrstuvwxyz 0123456789AFGHKJaicefk } do
          should allow_value(valid_nickname).for :nickname
        end          
      end
      
      it 'should reject characters not in {A->Z, a->z, 0->9}' do        
        for invalid_nickname in ['abc;123', 'abc.123', 'abc\\123', 'abc-123', 'abc>123', 'abc/123', 'abc#123', 'abc!123', 'abc~123', 'abc_123', 'vĩđạica'] do 
          should_not allow_value(invalid_nickname).for :nickname
        end                       
      end
      
      it 'should reject duplicate nickname' do
        FactoryGirl.create :user
        should validate_uniqueness_of(:nickname).case_insensitive
      end
      
    end
    
    describe 'password' do
      
      it { should validate_presence_of :password }
      
      it { should ensure_length_of(:password).is_at_least(5).is_at_most(100) }
      
      it 'should accept ascii characters' do
        should allow_value('ABCDEFGHIJKLMNOPKRSTUVWXYZabcdefghijklmnopkrstuvwxyz0123456789!@#$%^&*()-_=+\\|[{]};:\'",<.>/?' ).for :password
      end
      
      it 'should reject non-ascii characters' do
        should_not allow_value('vĩđạica').for :password
      end
      
      it 'validates password confirmaton' do       
        user = FactoryGirl.build :user
        user.password_confirmation = 'wrong'
        user.valid?.should be false
      end      
      
      it 'should not require password on update' do
        user = FactoryGirl.create :user
        user.password = nil
        user.should be_valid
      end
      
    end
    
    describe 'gender' do
      
      it {  should validate_presence_of :gender }
      
      it {  should ensure_inclusion_of(:gender).in_array User::GENDERS  }
      
    end
    
  end
  
  describe 'database indexes' do
    it { should have_db_index :email }
    it { should have_db_index :nickname }
  end
  
  describe 'methods ' do
    
    before :each do      
      @user = FactoryGirl.create :user
      @new_user = FactoryGirl.build :user
    end
    
    describe 'points_for_review' do
      
      it 'get the right number of points' do
        @user.has_10_user_points(:here).belongs_to(10.Points)
        @user.points_for_review(5).count.should be_equal(5)
      end
      
      it 'gives points that need to be reviewed higher priority than new points' do
        
        @data = [
          {:review_due_date => nil},
          {:effectively_reviewed_times => 1, :review_due_date => Date.today},
          {:effectively_reviewed_times => 1, :review_due_date => Date.yesterday}
        ]
        
        @user.has_user_points( @data, :here ).belongs_to( @data.count.Points )
        
        @user.points_for_review(2).map(&:id).sort.should == @user.user_points.where(['review_due_date in (?)', [Date.today, Date.yesterday] ]).map(&:id)
        
      end
      
    end
    
    describe 'advance_to_next_level' do
      
      it 'advances user to the next level' do
        Level.create_3
        @user.belongs_to Level.second        
        @user.advance_to_next_level
        @user.reload.level.should == Level.third
      end           
      
    end
    
    describe 'previous_questions' do
      
      it 'should returns all questions of previous levels' do              
        Level.create_3.has_3_lessons(:here).each_has_4_points(:here).each_has_3_questions
        @user.belongs_to Level.last        
        user_previous_question_ids = @user.previous_questions.map(&:id).sort
        real_previous_question_ids = Level.where(['id < ?',@user.level_id]).map{|level| level.questions.map(&:id) }.flatten.sort                
      end
      
    end
  
    describe 'password= method' do
      
      describe 'create new user' do     
        it 'should create salt' do        
          @new_user.salt.should_not be_blank
        end
        it 'should create hashed_password' do
          @new_user.hashed_password.should_not be_blank
        end
      end
      
      describe 'update password for user' do      
        it 'should not create salt' do
          expect{
            @user.password = 'somenewpassword'
          }.to_not change{@user.salt}      
        end
        it 'should change hashed_password' do       
          expect{
            @user.password = 'somenewpassword'
          }.to change{@user.hashed_password}      
        end
      end
        
    end
    
    describe 'authenticate method' do
        
      it 'should return user object with correct email and password' do      
        User.authenticate(@user.email, @user.password).should == @user
      end
      
      it 'should return user object with correct nickname and password' do      
        User.authenticate(@user.nickname, @user.password).should == @user
      end
      
      it 'should return nil with wrong email' do
        User.authenticate("wrongemail@mail.com", @user.password).should be_nil  
      end
      
      it 'should return nil with wrong nickname' do
        User.authenticate("wrong nickname", @user.password).should be_nil  
      end
      
      it 'should return nil with wrong password' do
        User.authenticate(@user.email, "wrongpassword").should be_nil
        User.authenticate(@user.nickname, "wrongpassword").should be_nil  
      end
      
    end
    
    describe 'authenticate_with_salt method' do     
        
      it 'should return user object with correct salt' do
        User.authenticate_with_salt(@user.id,@user.salt).should == @user
      end
      
      it 'should return nil with wrong salt' do
        User.authenticate_with_salt(@user.id,"not_a_correct_sault").should be_nil
      end
      
    end
    
    describe 'has_password? method' do
      
      it 'should return true with correct password' do
        @user.has_password?(@user.password).should be_true
      end
      
      it 'should return false with wrong password' do
        @user.has_password?('wrong_password').should be_false
      end
      
    end   
    
    describe 'confirm_registration method' do
      
      before :each do
        @inviter = FactoryGirl.create :user, :email => 'inviter@abc.com', :nickname => 'inviter'
        @inviter.invitations.create(:receiver_email => @user.email)
        @user.update_attribute :status, User::STATUSES[:not_confirmed]
      end
      
      describe 'with correct confirmation_hash' do
                              
        it 'should activate user' do          
          expect{ 
            @user.confirm_registration(@user.confirmation_hash)        
          }.to change{@user.reload.status}.from(User::STATUSES[:not_confirmed]).to(User::STATUSES[:active])
        end
        
        it 'should add current user as friend of inviter' do          
          @user.confirm_registration(@user.confirmation_hash)           
          @inviter.friends.map(&:id).should include(@user.id)  
        end
        
      end
      
      describe 'with incorrect confirmation_hash' do
      
        it 'should not activate user' do
          expect{ 
            @user.confirm_registration("wrong_confirmation_hash")        
          }.not_to change{@user.reload.status}
        end
        
        it 'should not add current user as friend of inviter' do          
          @user.confirm_registration(@user.confirmation_hash)          
          @inviter.friends.map(&:id).should include(@user.id)  
        end
      
      end
      
    end  
    
    describe 'activate method' do      
      it 'should change the user status to active' do
        @user.update_attribute :status, User::STATUSES[:not_confirm]
        expect{@user.activate}.to change{@user.reload.status}.to(User::STATUSES[:active])  
      end
      
    end
    
    describe 'is_status_{status}? methods' do
      
      it 'should return true if user status matches {status}' do
        statuses = [:active, :not_confirmed]
        statuses.each do |status|
          @user.status = User::STATUSES[status]
          @user.send("is_status_#{status}?").should be_true
        end
      end
      
      it 'should return false if user status does not match {status}' do
        statuses = [:active, :not_confirmed]
        statuses.each do |status|
          @user.status = 1000
          @user.send("is_status_#{status}?").should be_false
        end
      end
      
      it 'should raise exception if {status} is not valid' do      
        expect { @user.is_status_not_a_valid_status? }.to raise_exception(Exception, /not a valid status/) 
      end
      
    end
    
    describe 'friend_with? method' do
      
      before :each do      
        @another_user = FactoryGirl.create :user, :email => 'anotheruser@abc.com', :nickname => 'anotheruser'        
      end
      
      it 'should return false if two users are not friends' do
        @user.friend_with?(@another_user).should be_false
      end
      
      it 'should return true if two users are friends' do
        @user.friends << @another_user        
        @user.friend_with?(@another_user).should be_true
        @another_user.friend_with?(@user).should be_true
      end
      
    end
    
    describe 'allowed_to_take_test? method' do
      
      before :each do
        @test = TakenTest.one
        @user.belongs_to(Level.one)
        @test.belongs_to(@user).belongs_to(@user.level)                               
      end
      
      it 'return true if user has not taken the test for current level' do
        @user.taken_tests.delete_all
        @user.allowed_to_take_test?.should be_true
      end
      
      it 'return true if last failed test for current level is long enough' do        
        @test.update_attribute 'created_on', CONSTANTS['allowed_to_retake_test_after'].days.ago.to_date        
        @user.allowed_to_take_test?.should be_true
      end
      
      it 'return false if last failed test for current level is not long enough' do
        @test.update_attribute 'created_on', (CONSTANTS['allowed_to_retake_test_after'] - 1).days.ago.to_date
        @user.allowed_to_take_test?.should be_false
      end
      
    end
  
  end  
  
end
