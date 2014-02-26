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
      
      it { should validate_presence_of(:nickname).on(:update) }
      
      it { should_not validate_presence_of(:nickname).on(:create) }
      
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
           
      it 'does not require password confirmation on create' do
        user = FactoryGirl.build :user
        user.password_confirmation = 'wrong'
        user.should be_valid
      end
      
      it 'requires password confirmaton on update' do       
        user = FactoryGirl.create :user
        user.password_confirmation = 'wrong'
        user.should_not be_valid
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
    
    describe 'first_name' do
            
      it { should validate_presence_of(:first_name)}
      
    end
    
    describe 'last_name' do
            
      it { should validate_presence_of(:last_name) }
      
    end
    
  end
  
  describe 'database indexes' do
    it { should have_db_index :email }
    it { should have_db_index :nickname }
  end
  
  describe 'methods ' do
    
    before :each do      
      @user = FactoryGirl.create :user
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
    
    describe 'advance_to_next_active_lesson' do
      
      before :each do
        
        @level = Level.one
        @user.belongs_to @level        
        @lesson1, @lesson2 = 2.Lessons.belongs_to([@level])
        
        @level2 = Level.one        
        2.Lessons.belongs_to([@level2]) 
   
      end
      
      it 'advances user to the next active lesson' do
                
        @user.belongs_to @lesson1, :associate => :current_lesson     
        @user.advance_to_next_active_lesson
                
        @user.reload.current_lesson.id.should == @lesson1.next_active.id
        
      end
      
      it "updates user's level according to user's current lesson" do
        
        @lesson2.update_attribute :active, false
        
        @last_active_lesson_of_first_level = @level.lessons.active.last
        @first_active_lesson_of_the_second_level = @level2.first_active_lesson       
        @user.belongs_to @last_active_lesson_of_first_level, :associate => :current_lesson
        @user.advance_to_next_active_lesson
        
        @user.current_lesson.id.should be @first_active_lesson_of_the_second_level.id
        
        @user.level.id.should be @level2.id              
        
      end
      
      it "keeps user's current lesson intact if user's current lesson is the last lesson of the last level" do
        
        @lesson = @level2.lessons.active.last
        @lesson.move_to_bottom
        @user.belongs_to @lesson, :associate => :current_lesson        
        @user.advance_to_next_active_lesson
        
        @user.current_lesson.id.should be @lesson.id
        
      end
      
      it "updates the date user passes the test" do
        
        @user.belongs_to @lesson1, :associate => :current_lesson
        @user.advance_to_next_active_lesson
        @user.test_passed_date.should == Date.today
        
      end
      
    end
    
    describe 'add_points_of_current_lesson' do
      
      before :each do
        
        @lesson = Lesson.one.has_2_points
        @user.current_lesson = @lesson
        @user.save
        
        @user.add_points_of_current_lesson
        
      end
      
      it "adds all points of current lesson to user's point bag" do
                      
        ( @lesson.points.map(&:id) & @user.user_points.map(&:point_id) ).count.should be @lesson.points.size
        
      end
      
      it 'considers added points to be learnt' do
        
        @user.user_points.each do |user_point|
          
          user_point.effectively_reviewed_times.should be 1
          user_point.review_due_date.should == Date.today + 4
          user_point.reviewed_times.should be 1
          user_point.last_reviewed_date.should == Date.today
          user_point.reminded_times.should be 0
          
        end
        
      end
      
      it 'does not add points of the same lesson twice' do
        
        @user.add_points_of_current_lesson
        @user.user_points.size.should be @lesson.points.size
        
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
        
        before :each do
          @new_user = FactoryGirl.build :user
        end
        
        it 'should create salt' do        
          @new_user.salt.should_not be_blank
        end
        
        it 'should create hashed_password' do
          @new_user.hashed_password.should_not be_blank
        end
        
      end
      
      describe 'update password for user' do
        
        it 'should not create salt' do
          expect{ @user.password = 'somenewpassword'}.not_to change{@user.salt}
        end
        
        it 'should change hashed_password' do
          expect{ @user.password = 'somenewpassword' }.to change{@user.hashed_password} 
        end              
        
        it 'keeps hashed password unchanged if passed-in value is blank' do
          expect{ @user.password = ''}.not_to change{@user.hashed_password}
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
      
      it 'should return true if passed-in user is a friend' do
        @user.friends << @another_user        
        @user.friend_with?(@another_user).should be true
        @another_user.friend_with?(@user).should be false
      end
      
    end
    
    describe 'can_take_test? method' do
      
      before :each do
        @test = TakenTest.one
        @user.belongs_to(Lesson.one, :associate => :current_lesson)
        @test.belongs_to(@user).belongs_to(@user.current_lesson)
      end
      
      it 'return true if user has not taken the test for current lesson' do
        @user.taken_tests.delete_all
        @user.can_take_test?.should be_true
      end
      
      it 'return true if last failed test for current level is long enough' do        
        @test.update_attribute 'created_on', CONSTANTS['allowed_to_retake_test_after'].days.ago.to_date
        @user.can_take_test?.should be_true
      end
      
      it 'return :wait if last failed test for current level is not long enough' do
        @test.update_attribute 'created_on', (CONSTANTS['allowed_to_retake_test_after'] - 1).days.ago.to_date
        @user.can_take_test?.should be :wait
      end
      
      it 'return :review_needed if user has points needed to be reviewed' do
                
        @user.should_receive(:has_due_points?).and_return(true)
        
        @user.can_take_test?.should be :review_needed
        
      end
            
    end
    
    describe 'has_due_points?' do
      
      before :each do
        
        @user.belongs_to (Lesson.one.has_3_points), associate: :current_lesson
              
        @user.add_points_of_current_lesson
        
      end
      
      it 'returns true if user has at least one due points' do
                          
        @user.user_points.first.update_attribute :review_due_date, Date.today
        
        @user.has_due_points?.should be true
        
      end
      
      it 'returns false if user has at least one due points' do              
        
        @user.has_due_points?.should be false
        
      end
      
    end
    
    describe 'top_friends' do
      
      before :each do
        
        3.Users
        4.Levels
        Level.serial_update(number: [1, 2, 3, 4])
        
        @user    = User.first.belongs_to  Level.fourth
        @friend1 = User.third.belongs_to  Level.third
        @friend2 = User.fourth.belongs_to Level.second
        @friend3 = User.second.belongs_to Level.first
                                
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
        
      end
      
      it 'orders user and friends according to highest level' do
        
        @user.top_friends.map(&:id).should == [@user, @friend1, @friend2, @friend3].map(&:id)
        
      end
      
      it 'does not include non-friend users' do
        
        @not_a_friend = User.one.belongs_to Level.fourth
        
        @user.top_friends.map(&:id).include?(@not_a_friend.id).should be false
        
      end
      
      it 'returns the right number of users according passed-in max parameter' do
        maxs = [2,3]
        maxs.each do |max|
          @user.top_friends(max).map(&:id).count.should be max
        end
      end
      
    end
    
    describe 'send_invitations_to' do
      
      before :each do
        
        @unregistered_emails = ['new@example.com', 'new2@example.com']
        
        @registered_emails   = ['existing@example.com', 'existing2@example.com']
        User.has @registered_emails.map{|email| {email: email} }
       
        @user.send_invitations_to(@registered_emails + @unregistered_emails)        
        
      end
      
      it 'only sends invitation to unregistered emails' do
                
        @user.invitations.map(&:receiver_email).should == @unregistered_emails
          
      end          
      
      it 'makes members with registered emails become friends' do
        
        @user.friends.map(&:email).should == @registered_emails
        
      end
      
      it 'does not raise error if passed-in array of emails is empty' do
        expect{ @user.send_invitations_to [] }.not_to raise_error
      end
      
    end
    
    describe 'pick_friend_emails' do
      
      before :each do
        
        @friend_emails   = ['friend1@example.com', 'friend2@example.com']
        @stranger_emails = ['strainger1@example.com', 'strainger2@example.com']
        
        friends = User.has( @friend_emails.map{|friend_email| { email: friend_email } } )
        @user.has_friendships( friends.map{|friend| { friend_id: friend.id } } )
        
      end
      
      it "picks out friends' emails from a list of email" do
                      
        @user.pick_out_emails_of_friends( @friend_emails + @stranger_emails ).sort.should == @friend_emails.sort
        
      end
      
      it "returns an empty array if there are no friends's mails" do
        
        @user.pick_out_emails_of_friends( @stranger_emails ).should == []
        
      end
      
    end
    
    describe 'previous_active_lessons' do
      
      before :each do
        
        25.Lessons.belongs_to 5.Levels
  
        Level.first.update_attribute(:number, Level.last.number + 1)
        
        Level.all.each {|level| level.lessons.last.move_higher  } # change lesson position
          
        Lesson.first.update_attribute :active, false        
        
        @current_level = Level.order(:number).first(3).last
        
        current_lesson = @current_level.lessons.order(:position).first(3).last
            
        @user.current_lesson = current_lesson
        
        @user.save
        
      end
      
      it 'contains all active lessons from previous level' do
                      
        previous_levels = Level.where(['number < ?',  @user.current_lesson.level.number]).map(&:id)
        
        active_lessons_from_previous_levels =  Lesson.where(['active = ? AND level_id IN (?)', true, previous_levels]).map(&:id).sort
        
        previous_active_lessons = @user.previous_active_lessons.map(&:id).sort
        
        ( previous_active_lessons & active_lessons_from_previous_levels ).should == active_lessons_from_previous_levels
        
      end
      
      it 'contains all previous active lessons from current level and the current lesson' do
        
        previous_active_lessons_from_current_level = Lesson.where(['active = ? AND level_id = ? AND position <= ?', true, @user.current_lesson.level.id, @user.current_lesson.position]).map(&:id).sort
        
        previous_active_lessons = @user.previous_active_lessons.map(&:id).sort
        
        ( previous_active_lessons & previous_active_lessons_from_current_level ).should == previous_active_lessons_from_current_level
        
      end
      
    end
        
  end
  
  describe 'callbacks' do
    
    context 'before create' do
      
      before :each do
        @user = FactoryGirl.build :user
      end
      
      it 'set level to the first level' do
        1.Level       
        @user.save!
        @user.level.id.should be Level.order('number ASC').first.id
      end
      
      it 'set current lesson to the first lesson' do
        1.Lesson       
        @user.save!
        @user.current_lesson.id.should be Lesson.first.id
      end
      
    end
    
  end
  
end
