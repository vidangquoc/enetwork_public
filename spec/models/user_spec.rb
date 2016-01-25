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
            
    describe 'password' do
      
      it { should validate_presence_of :password }
      
      it { should validate_length_of(:password).is_at_least(5).is_at_most(100) }
      
      it 'should accept ascii characters' do
        should allow_value('ABCDEFGHIJKLMNOPKRSTUVWXYZabcdefghijklmnopkrstuvwxyz0123456789!@#$%^&*()-_=+\\|[{]};:\'",<.>/?' ).for :password
      end
      
      it 'should reject non-ascii characters' do
        should_not allow_value('vĩđạica').for :password
      end
           
      it 'does not require password confirmation on create' do
        user = FactoryGirl.build :user
        user.password_confirmation = 'wrong'
        expect(user).to be_valid
      end
      
      it 'requires password confirmaton on update' do       
        user = FactoryGirl.create :user
        user.password_confirmation = 'wrong'
        expect(user).not_to be_valid
      end
            
      it 'should not require password on update' do
        user = FactoryGirl.create :user
        user.password = nil
        expect(user).to be_valid
      end
      
    end
    
    describe 'gender' do
      
      #it {  should validate_presence_of :gender }
      
      it {  should validate_inclusion_of(:gender).in_array User::GENDERS  }
      
    end
    
    describe 'first_name' do
            
      it { should validate_presence_of(:first_name)}
      
    end
    
    describe 'last_name' do
            
      it { should validate_presence_of(:last_name) }
      
    end
    
    describe 'image_of_beloved' do
      it { should validate_presence_of(:image_of_beloved).on(:image_of_beloved_uploader) }      
    end
    
    describe 'relationship_to_beloved' do
      it { should validate_presence_of(:relationship_to_beloved).on(:image_of_beloved_uploader) }      
    end
    
  end
  
  describe 'database indexes' do
    it { should have_db_index :email }    
  end
  
  describe 'methods ' do
    
    before :each do      
      @user = User.one
      @user.belongs_to Level.one
      @user.reload
    end
    
    describe 'points_for_review' do
      
      before :each do
        @user.has_10_user_points(:assoc).belongs_to(10.Points)
      end
      
       it 'does not get new points' do
        expect(@user.points_for_review(5).count).to be 0
      end
      
      it 'does not get undue points' do
        @user.user_points.update_all review_due_date: DateTime.now.tomorrow.to_date # do not user Date.tomorrow here, there is a subtle bug with it
        expect(@user.points_for_review(5).count).to be 0
      end
      
      it 'get the right number of points' do
        @user.user_points.update_all review_due_date: DateTime.now.yesterday.to_date # do not user Date.yesterday here, there is a subtle bug with it
        expect(@user.points_for_review(5).count).to be 5
      end
      
      #it 'gives points that need to be reviewed higher priority than new points' do
      #  
      #  @data = [
      #    {:review_due_date => nil},
      #    {:effectively_reviewed_times => 1, :review_due_date => Date.today},
      #    {:effectively_reviewed_times => 1, :review_due_date => Date.yesterday}
      #  ]
      #  
      #  @user.has_user_points( @data, :assoc ).belongs_to( @data.count.Points )
      #  
      #  expect(@user.points_for_review(2).map(&:id).sort).to eq @user.user_points.where(['review_due_date in (?)', [Date.today, Date.yesterday] ]).map(&:id)
      #  
      #end
      
    end
    
    describe 'new_points_to_learn' do
      
      before :each do
        (l1, current_lesson, l3, l4 = 4.Lessons.belongs_to(2.Syllabus))
        .each_has_10_points
        @user.belongs_to_current_lesson current_lesson
      end
      
      it "gets new points from current lesson" do
        expect(@user.new_points_to_learn.map(&:id) - @user.current_lesson.points.map(&:id)).to eq []
      end
      
      it "returns the number of points correctly" do
        expect(@user.new_points_to_learn(5).count).to be 5
      end
      
      it "sorts the returned points according to their 'position'" do
        new_points_to_learn = @user.new_points_to_learn
        expect(new_points_to_learn.map(&:id)).to eq(new_points_to_learn.sort_by(&:position).map(&:id))
      end
      
      it "does not return points that has already been in user's point bag" do
        
        point1   = @user.current_lesson.points.sample
        point2 = @user.current_lesson.next_active.points.sample
        @user.has_user_points([{point_id: point1.id}, {point_id: point2.id}])
        new_points_to_learn_ids = @user.new_points_to_learn(1000).map(&:id)
        
        expect(new_points_to_learn_ids & [point1.id, point2.id]).to eq []
        
      end
      
      it "gets points from the next active lesson if the current lesson doesn't have enough points" do
        
        point_ids_in_current_lesson = @user.current_lesson.points.map(&:id)
        point_ids_in_next_active_lesson = @user.current_lesson.next_active.points.map(&:id)
        
        ids_of_new_points_to_learn = @user.new_points_to_learn(15).map(&:id)
        point_ids_chosen_from_next_active_lesson = ids_of_new_points_to_learn - point_ids_in_current_lesson

        expect(ids_of_new_points_to_learn.count).to be 15
        expect( (point_ids_chosen_from_next_active_lesson & point_ids_in_next_active_lesson).sort ).to eq point_ids_chosen_from_next_active_lesson
        
      end
      
      it "does not get points from unactive lessons" do
        
        next_lesson = @user.current_lesson.next_active
        next_lesson.update_attribute :active, false
        ids_of_new_points_to_learn = @user.new_points_to_learn(15).map(&:id)
        
        expect(ids_of_new_points_to_learn.count).to be 15
        expect(ids_of_new_points_to_learn & next_lesson.points.map(&:id)).to eq []
        
      end
      
      it "does not get invalid points" do
        
        invalid_point = @user.current_lesson.points.sample
        invalid_point.update_attribute :is_valid, false
        ids_of_new_points_to_learn = @user.new_points_to_learn(100).map(&:id)
        
        expect(ids_of_new_points_to_learn).not_to include(invalid_point.id)
        
      end
      
    end
    
    describe 'advance_to_next_active_lesson' do
      
      before :each do
        
        @syllabus = Syllabus.one          
        @lesson1, @lesson2 = 2.Lessons.belongs_to([@syllabus])
        
        @syllabus2 = Syllabus.one        
        2.Lessons.belongs_to([@syllabus2]) 
   
      end
      
      it 'advances user to the next active lesson' do
                
        @user.belongs_to_current_lesson @lesson1 
        @user.advance_to_next_active_lesson
                
        expect(@user.reload.current_lesson.id).to eq @lesson1.next_active.id
        
      end
      
      it "keeps user's current lesson intact if user's current lesson is the last lesson of the last syllabus" do
        
        @lesson = @syllabus2.lessons.active.last
        @lesson.move_to_bottom
        @user.belongs_to_current_lesson @lesson    
        @user.advance_to_next_active_lesson
        
        expect(@user.current_lesson.id).to be @lesson.id
        
      end
      
      it "updates the date user passes the test" do
        
        @user.belongs_to_current_lesson @lesson1
        @user.advance_to_next_active_lesson
        expect(@user.test_passed_date).to eq Date.today
        
      end
      
    end
    
    describe 'add_points_of_current_lesson' do
      
      before :each do
        
        @level1, @level2, @level3 = 3.Levels
        @lesson = Lesson.one.has_2_points
        @user.current_lesson = @lesson        
        @user.save
        
      end
      
      it "adds all valid points of current lesson to user's point bag" do
        
        @user.add_points_of_current_lesson
        
        expect(( @lesson.points.map(&:id) & @user.user_points.map(&:point_id) ).count).to be @lesson.points.size
        
      end
      
      it 'considers added points to be learnt' do
        
        @user.add_points_of_current_lesson
        
        @user.user_points.each do |user_point|
          
          expect(user_point.effectively_reviewed_times).to be 1
          expect(user_point.review_due_date).to eq Date.today + 4
          expect(user_point.reviewed_times).to be 1
          expect(user_point.last_reviewed_date).to eq Date.today
          expect(user_point.reminded_times).to be 0
          
        end
        
      end
      
      it 'does not add points that have already been added' do
        
        added_point = @user.current_lesson.points.sample
        
        @user.has_user_points([{point_id: added_point.id}])
                
        @user.add_points_of_current_lesson
        
        expect(@user.user_points.where(point_id: added_point).count).to be 1
        
      end
      
      it 'does not add invalid points' do
        
        invalid_point = @lesson.points.first
        invalid_point.update_attribute :is_valid, false
               
        @user.add_points_of_current_lesson
        expect(@user.user_points.map(&:point_id)).not_to include(invalid_point.id)
        
      end
      
      it "update user's core" do
        @lesson.points.first.update_attribute :is_valid, false
        @user.update_attribute :score, 100
        expect{@user.add_points_of_current_lesson}.to change{@user.score}.by(1)
      end
      
      it "returns added score" do
        result = @user.add_points_of_current_lesson 
        expect(result[:added_score]).to be 2
      end
      
      it "updates user's level" do
        @user.update_attributes level_id: @level2.id, score: @level2.highest_score - 1
        @user.add_points_of_current_lesson
        expect(@user.reload.level_id).to be @level3.id
      end
      
      it "creates a 'FinishLesson' action and returns the action id" do
        result = @user.add_points_of_current_lesson 
        expect(UserFinishLessonAction.count).to be 1
        expect(result[:action_id]).not_to be nil
      end
    
      context "user's level has not changed" do
        it "returns 0" do
          @user.update_attributes level_id: @level2.id, score: @level1.highest_score + 1
          @result = @user.add_points_of_current_lesson
          expect(@result[:level_changed]).to be 0
        end
      end
      
      context "user's level has gone up" do
        
        before :each do
          @user.update_attributes level_id: @level2.id, score: @level2.highest_score - 1
          @result = @user.add_points_of_current_lesson
        end
        
        it "returns 1" do
          expect(@result[:level_changed]).to be 1
        end
        
      end
      
      it "provides necessary data for notifications to be sent correctly" do
        
        (@friend1, @friend2, @friend3 = 3.Users).serial_update(score: [1, 2, 3])
        [@level1, @level2, @level3].serial_update(highest_score: [2, 4, 6])
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
        @user.update_attributes(score: 1, level: @level1)
        
        result = @user.add_points_of_current_lesson # + 2 score after being processed
        
        expect(result[:overcome_friends].sort).to eq [@friend1.name, @friend2.name].sort
        
        #check notifications are created correctly
        expect(NotificationFinishLesson.count).to be > 1
        expect(NotificationOvercomeFriend.count).to be > 1
        expect(NotificationReachNewLevel.count).to be > 1
        
        expect { # test if notifications are sent correctly
          NotificationFinishLesson.all.map(&:process)
          NotificationOvercomeFriend.all.map(&:process)
          NotificationReachNewLevel.all.map(&:process)
        }.not_to raise_exception
        
      end
      
    end
    
    describe "put_points_to_bag" do
      
      before :each do
        
        10.Points.belongs_to(2.Lessons)
        @user.update_attribute :current_lesson, Lesson.first
        @point1, @point2 = Point.limit(2)
        @point_ids = [@point1.id, @point2.id]
        
        @level1, @level2, @level3 = 3.Levels
        
      end
      
      it "adds points to user's point bag" do
        
        @user.put_points_to_bag(@point_ids)
        
        expect(@point_ids - @user.points.map(&:id)).to eq []
        
      end
      
      it 'considers added points to be learnt' do
        
        @user.put_points_to_bag(@point_ids)
        
        @user.user_points.each do |user_point|
          
          expect(user_point.effectively_reviewed_times).to be 1
          expect(user_point.review_due_date).to eq Date.today + 4
          expect(user_point.reviewed_times).to be 1
          expect(user_point.last_reviewed_date).to eq Date.today
          expect(user_point.reminded_times).to be 0
          
        end
        
      end
      
      it 'does not add the same point twice' do
        
        @user.put_points_to_bag(@point_ids)
        @user.put_points_to_bag([@point1.id])
        
        expect(@user.user_points.size).to be 2
        
      end
      
      it 'does not add invalid points' do
        
        @point1.update_attribute :is_valid, false
        @user.put_points_to_bag(@point_ids)
        
        expect(@user.user_points.map(&:point_id)).not_to include(@point1.id)
        
      end
      
      it "updates user's score" do
        expect{@user.put_points_to_bag(@point_ids)}.to change{@user.score}.by(2)
      end
      
      it "returns added score" do
        result = @user.put_points_to_bag(@point_ids)
        expect(result[:added_score]).to be 2
      end
      
      context "points put to the user's point bag have gotten from a lesson different from current lesson" do
        
        it "updates the user's current lesson" do
          
          (lesson1, current_lesson, lesson3 = 3.Lessons)
          .belongs_to(1.Syllabus)
          .each_has_3_points
          @user.update_attribute :current_lesson, current_lesson
          point_ids = @user.current_lesson.points.map(&:id) + lesson3.points.first(2).map(&:id)
          
          @user.put_points_to_bag(point_ids)          
          expect(@user.reload.current_lesson.id).to be lesson3.id          
          
        end
        
      end
      
      context "user's level has not changed" do
        
        it "returns 0" do
          @user.update_attributes level_id: @level2.id, score: @level1.highest_score + 1
          result = @user.put_points_to_bag(@point_ids)
          expect(result[:level_changed]).to be 0
        end
        
      end
      
      context "user's level has gone up" do
        
        before :each do
          @user.update_attributes level_id: @level2.id, score: @level2.highest_score - 1
          @result = @user.put_points_to_bag(@point_ids)
        end
        
        it "updates user's level" do
          expect(@user.reload.level_id).to be @level3.id
        end
        
        it "returns 1" do
          expect(@result[:level_changed]).to be 1
        end
        
      end
      
      it "creates a 'ReviewPoint' action and returns the action id" do
        result = @user.put_points_to_bag(@point_ids)
        expect(UserReviewPointAction.count).to be 1
        expect(result[:action_id]).not_to be nil
      end
      
      it "provides necessary data for notifications to be sent correctly" do
        
        (@friend1, @friend2, @friend3 = 3.Users).serial_update(score: [1, 2, 3])
        [@level1, @level2, @level3].serial_update(highest_score: [2, 4, 6])
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
        @user.update_attributes(score: 1, level: @level1)
        
        result = @user.put_points_to_bag(@point_ids) # + 2 score after being processed
        
        expect(result[:overcome_friends].sort).to eq [@friend1.name, @friend2.name].sort
        
        #check notifications are created correctly
        expect(NotificationPointReviewed.count).to be > 1
        expect(NotificationOvercomeFriend.count).to be > 1
        expect(NotificationReachNewLevel.count).to be > 1
        
        expect { # test if notifications are sent correctly
          NotificationFinishLesson.all.map(&:process)
          NotificationOvercomeFriend.all.map(&:process)
          NotificationReachNewLevel.all.map(&:process)
        }.not_to raise_exception
        
      end
      
    end
        
    describe 'password= method' do
      
      describe 'create new user' do
        
        before :each do
          @new_user = FactoryGirl.build :user
        end
        
        it 'should create salt' do        
          expect(@new_user.salt).not_to be_blank
        end
        
        it 'should create hashed_password' do
          expect(@new_user.hashed_password).not_to be_blank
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
        expect(User.authenticate(@user.email, @user.password)).to eq @user
      end      
      
      it 'should return nil with wrong email' do
        expect(User.authenticate("wrongemail@mail.com", @user.password)).to be_nil  
      end
            
      it 'should return nil with wrong password' do
        expect(User.authenticate(@user.email, "wrongpassword")).to be_nil        
      end
      
    end
    
    describe 'authenticate_with_salt method' do     
        
      it 'should return user object with correct salt' do
        expect(User.authenticate_with_salt(@user.id,@user.salt)).to eq @user
      end
      
      it 'should return nil with wrong salt' do
        expect(User.authenticate_with_salt(@user.id,"not_a_correct_sault")).to be_nil
      end
      
    end
    
    describe 'has_password? method' do
      
      it 'should return true with correct password' do
        expect(@user.has_password?(@user.password)).to be true
      end
      
      it 'should return false with wrong password' do
        expect(@user.has_password?('wrong_password')).to be false
      end
      
    end   
    
    describe 'confirm_registration method' do
      
      before :each do
        @inviter = FactoryGirl.create :user, :email => 'inviter@abc.com'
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
          expect(@inviter.friends.map(&:id)).to include(@user.id)  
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
          expect(@inviter.friends.map(&:id)).to include(@user.id)  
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
          expect(@user.send("is_status_#{status}?")).to be true
        end
      end
      
      it 'should return false if user status does not match {status}' do
        statuses = [:active, :not_confirmed]
        statuses.each do |status|
          @user.status = 1000
          expect(@user.send("is_status_#{status}?")).to be false
        end
      end
      
      it 'should raise exception if {status} is not valid' do      
        expect { @user.is_status_not_a_valid_status? }.to raise_exception(Exception, /not a valid status/) 
      end
      
    end
    
    describe 'friend_with? method' do
      
      before :each do      
        @another_user = FactoryGirl.create :user, :email => 'anotheruser@abc.com'
      end
      
      it 'should return false if two users are not friends' do
        expect(@user.friend_with?(@another_user)).to be false
      end
      
      it 'should return true if passed-in user is a friend' do
        @user.friends << @another_user        
        expect(@user.friend_with?(@another_user)).to be true
        expect(@another_user.friend_with?(@user)).to be false
      end
      
    end
    
    describe 'can_take_test? method' do
      
      before :each do
        @test = TakenTest.one
        @user.belongs_to_current_lesson Lesson.one
        @test.belongs_to(@user).belongs_to(@user.current_lesson)
      end
      
      it 'return true if user has not taken the test for current lesson' do
        @user.taken_tests.delete_all
        expect(@user.can_take_test?).to be true
      end
      
      it 'return true if last failed test for current syllabus is long enough' do        
        @test.update_attribute 'created_on', CONSTANTS['allowed_to_retake_test_after'].days.ago.to_date
        expect(@user.can_take_test?).to be true
      end
      
      it 'return :wait if last failed test for current syllabus is not long enough' do
        @test.update_attribute 'created_on', (CONSTANTS['allowed_to_retake_test_after'] - 1).days.ago.to_date
        expect(@user.can_take_test?).to be :wait
      end
      
      it 'return :review_needed if user has points needed to be reviewed' do
                
        expect(@user).to receive(:has_due_points?).and_return(true)
        
        expect(@user.can_take_test?).to be :review_needed
        
      end
            
    end
    
    describe 'has_due_points?' do
      
      before :each do
        
        @user.belongs_to Level.one
        
        @user.belongs_to_current_lesson Lesson.one.has_3_points
              
        @user.add_points_of_current_lesson
        
      end
      
      it 'returns true if user has at least one due points' do
                          
        @user.user_points.first.update_attribute :review_due_date, Date.today
        
        expect(@user.has_due_points?).to be true
        
      end
      
      it 'returns false if user has at least one due points' do              
        
        expect(@user.has_due_points?).to be false
        
      end
      
    end
    
    describe 'top_friends' do
      
      before :each do
        
        3.Users
        
        @user, @friend1, @friend2, @friend3 = User.first, User.third, User.fourth, User.second
        
        @user.update_attribute :score, 40
        @friend1.update_attribute :score, 30
        @friend2.update_attribute :score, 20
        @friend3.update_attribute :score, 10
                                
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
        
      end
      
      it 'orders user and friends according to score' do
        
        expect(@user.top_friends.map(&:id)).to eq [@user, @friend1, @friend2, @friend3].map(&:id)
        
      end
      
      it 'does not include non-friend users' do
        
        @not_a_friend = User.one
        @not_a_friend.update_attribute :score, 40
        
        expect(@user.top_friends.map(&:id).include?(@not_a_friend.id)).to be false
        
      end
      
      it 'returns the right number of users according passed-in max parameter' do
        maxs = [2,3]
        maxs.each do |max|
          expect(@user.top_friends(max).map(&:id).count).to be max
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
                
        expect(@user.invitations.map(&:receiver_email)).to eq @unregistered_emails
          
      end          
      
      it 'makes members with registered emails become friends' do
        
        expect(@user.friends.map(&:email)).to eq @registered_emails
        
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
                      
        expect(@user.pick_out_emails_of_friends( @friend_emails + @stranger_emails ).sort).to eq @friend_emails.sort
        
      end
      
      it "returns an empty array if there are no friends's mails" do
        
        expect(@user.pick_out_emails_of_friends( @stranger_emails )).to eq []
        
      end
      
    end
    
    describe 'previous_active_lessons' do
      
      before :each do
        
        25.Lessons.belongs_to 5.Syllabuses
  
        Syllabus.first.update_attribute(:syllabus_order, Syllabus.last.syllabus_order + 1)
        
        Syllabus.all.each {|syllabus| syllabus.lessons.last.move_higher  } # change lesson position
          
        Lesson.first.update_attribute :active, false        
        
        @current_syllabus = Syllabus.order(:syllabus_order).first(3).last
        
        current_lesson = @current_syllabus.lessons.order(:position).first(3).last
            
        @user.current_lesson = current_lesson
        
        @user.save
        
      end
      
      it 'contains all active lessons from previous syllabus' do
                      
        previous_syllabuses = Syllabus.where(['syllabus_order < ?',  @user.current_lesson.syllabus.syllabus_order]).map(&:id)
        
        active_lessons_from_previous_syllabuses =  Lesson.where(['active = ? AND syllabus_id IN (?)', true, previous_syllabuses]).map(&:id).sort
        
        previous_active_lessons = @user.previous_active_lessons.map(&:id).sort
        
        expect(( previous_active_lessons & active_lessons_from_previous_syllabuses )).to eq active_lessons_from_previous_syllabuses
        
      end
      
      it 'contains all previous active lessons from current syllabus and the current lesson' do
        
        previous_active_lessons_from_current_syllabus = Lesson.where(['active = ? AND syllabus_id = ? AND position <= ?', true, @user.current_lesson.syllabus.id, @user.current_lesson.position]).map(&:id).sort
        
        previous_active_lessons = @user.previous_active_lessons.map(&:id).sort
        
        expect(( previous_active_lessons & previous_active_lessons_from_current_syllabus )).to eq previous_active_lessons_from_current_syllabus
        
      end
      
    end
    
    describe 'calculate_score' do
      
      before :each do
        
        @point1, @point2, @point3 = 3.Points
        
        @data = [
          {:effectively_reviewed_times => 0, point_id: @point1.id},
          {:effectively_reviewed_times => 1, point_id: @point2.id},
          {:effectively_reviewed_times => 2, point_id: @point3.id}
        ]
        
      end
      
      it "calculate user's score by summing up effective review times of user points" do
        
        @user.has_user_points(@data)
        
        expect(@user.calculate_score).to be 3
        
      end
      
      it "ignores effective review times which is greater than 10" do
        
        @data.push({:effectively_reviewed_times => 11})
        
        @user.has_user_points(@data)
        
        expect(@user.calculate_score).to be 13
        
      end
      
      it "accepts an array of point ids to calculate score" do
        
        @user.has_user_points(@data, :assoc)
        
        expect(@user.calculate_score([@point1.id, @point2.id])).to be 1
        
      end
    
    end
  
    describe 'process_review' do
      
      before :each do
        
        @data = [
          {:effectively_reviewed_times => 0},        
          {:effectively_reviewed_times => 1},
          {:effectively_reviewed_times => 2},
          {:effectively_reviewed_times => 3},
          {:effectively_reviewed_times => 4},
          {:effectively_reviewed_times => 5},
          {:effectively_reviewed_times => 6},
          {:effectively_reviewed_times => 7},
          {:effectively_reviewed_times => 8},
          {:effectively_reviewed_times => 9},
          {:effectively_reviewed_times => 10},
          {:effectively_reviewed_times => 11},
          {:effectively_reviewed_times => 12}
        ]
         
        (@up0, @up1, @user_point2, @up3, @up4, @up5, @up6, @up7, @up8, @up9, @up10, @up11, @up12 = @user.has_user_points(@data, :assoc))
        .belongs_to( @data.count.Points )
        
        @level1, @level2, @level3 = 3.Levels
        
        @user.update_attribute :level_id, @level1.id
        
      end
      
      it 'sets effective review times correctly' do
        
        review_data = {
          @up0.point_id => 0,
          @up1.point_id => 1,
          @user_point2.point_id => 2,
          @up3.point_id => 3
        }
        
        @user.process_review(review_data)
        
        expect(@up0.reload.effectively_reviewed_times).to be 1
        expect(@up1.reload.effectively_reviewed_times).to be 2
        expect(@user_point2.reload.effectively_reviewed_times).to be 2
        expect(@up3.reload.effectively_reviewed_times).to be 1
            
      end
      
      it "updates user's core" do
        
        review_data = {
          @up0.point_id => 0, # + 1 score after being processed
          @up1.point_id => 1, # + 1 score after being processed
          @user_point2.point_id => 2, # + 0 score after being processed
          @up3.point_id => 3, # - 2 score after being processed
          @up4.point_id => 4, # - 3 score after being processed
        }
        
        expect{@user.process_review(review_data)}.to change{@user.score}.by(-3)
        
      end
      
      it "returns score change" do
        
        review_data = {
          @up0.point_id => 0, # + 1 score after being processed
          @up1.point_id => 1, # + 1 score after being processed
        }
        
        result = @user.process_review(review_data)
        expect(result[:score_change]).to be 2
        
      end
      
      describe "level change" do
        
        before :each do                  
          
          @review_data = {
            @up0.point_id => 0, # + 1 score after being processed
            @up1.point_id => 1, # + 1 score after being processed          
          }
          
        end
        
        context "user's level has gone up" do
          
          before :each do
            @user.update_attributes level_id: @level2.id, score: @level2.highest_score - 1
            @result = @user.process_review(@review_data)
          end
          
          it "updates user's level" do
            expect(@user.reload.level_id).to be @level3.id
          end
          
          it "returns 1" do
            expect(@result[:level_changed]).to be 1
          end
          
        end
        
        it "returns 0 if user's level has not changed" do
          @user.update_attributes level_id: @level2.id, score: @level1.highest_score + 1
          result = @user.process_review(@review_data)
          expect(result[:level_changed]).to be 0
        end
        
        it "returns -1 if user's level has gone down" do
          @review_data = {
            @up3.point_id => 3, # - 2 score after being processed
          }
          @user.update_attributes level_id: @level2.id, score: @level1.highest_score + 1
          result = @user.process_review(@review_data)
          expect(result[:level_changed]).to equal(-1)
        end
        
      end          
      
      it "creates a 'ReviewPoint' action and returns the action id" do
        
        review_data = {
          @up0.point_id => 0, # + 1 score after being processed
          @up1.point_id => 1, # + 1 score after being processed          
        }
        
        result = @user.process_review(review_data)
        
        expect(UserReviewPointAction.count).to be 1
        expect(result[:action_id]).not_to be nil
        
      end
      
      it "provides necessary data for notifications to be sent correctly" do
        
        (@friend1, @friend2, @friend3 = 3.Users).serial_update(score: [1, 2, 3])
        [@level1, @level2, @level3].serial_update(highest_score: [2, 4, 6])
        @user.has_friendships([{friend_id: @friend1.id}, {friend_id: @friend2.id}, {friend_id: @friend3.id}])
        @user.update_attributes(score: 1, level: @level1)
        
        review_data = {
          @up0.point_id => 0, # + 1 score after being processed
          @up1.point_id => 1, # + 1 score after being processed          
        }
        
        result = @user.process_review(review_data)
        
        expect(result[:overcome_friends].sort).to eq [@friend1.name, @friend2.name].sort
        
        #check notifications are created correctly
        expect(NotificationPointReviewed.count).to be > 1
        expect(NotificationOvercomeFriend.count).to be > 1
        expect(NotificationReachNewLevel.count).to be > 1
        
        expect { # test if notifications are sent correctly
          NotificationFinishLesson.all.map(&:process)
          NotificationOvercomeFriend.all.map(&:process)
          NotificationReachNewLevel.all.map(&:process)
        }.not_to raise_exception
        
      end
          
    end
    
    describe "name" do      
      it "returns middle name + first name if middle name is present" do
        @user.update_attributes first_name: 'Vi', middle_name: 'Quoc', last_name: 'Dang'
        expect(@user.name).to eq "Quoc Vi"
      end
      it "returns first name + first name if middle name is not present" do
        @user.update_attributes first_name: 'Vi', middle_name: '', last_name: 'Dang'
        expect(@user.name).to eq "Dang Vi"
      end
    end
    
    describe 'generate_password' do
      
      it 'generates a password that starts with 3 letters and ends with 3 digits' do
        
        @user.generate_password
        
        expect(@user.password.length).to be 6
        
        expect(@user.password).to match(/[a-z]{3}[0-9]{3}/)
        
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
        expect(@user.level.id).to be Level.order('highest_score ASC').first.id
      end
      
      it 'set current lesson to the first lesson' do
        1.Lesson       
        @user.save!
        expect(@user.current_lesson.id).to be Lesson.first.id
      end
      
    end
    
  end
  
end