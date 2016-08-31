require 'spec_helper_1.0.0'

describe Api::ReviewsController do
  
  render_views

  before :each do
    
    4.Levels
    2.Lessons.belongs_to(2.Syllabus).each_has_3_points
    populate_associated_objects_for_points
    
    @user = User.one
    @user.belongs_to Level.first
    @user.belongs_to_current_lesson Lesson.second
    
    sign_in @user
    
  end

  describe "GET #init_review" do
    
    before :each do
      @user.belongs_to Level.second
    end
    
    context "there are due skills" do
    
      before :each do
        
        @user.has_3_reviews(:assoc).belongs_to(Point.limit(3).to_a)
        Review.all.each do |review|
          review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill}})
        end
             
        get :init_review
        
      end
    
      it "returns correct data" do
        
        should respond_with 200
        
        response_data = json_response
        
        expect(response_data.mode).to eq "reviewing"
        expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
        expect(response_data.due_points).to eq @user.number_of_due_points
        expect(response_data.total_points).to eq @user.reviews.size
        expect(response_data.points.count).to eq Constants.number_of_skills_for_reviewing
        
        assert_returned_point_data(response_data.points.first)
        
      end
      
    end
    
    context "there are no due skills and there are new points to learn" do
      
      before :each do
        get :init_review
      end
      
      it "returns correct data" do
        
        should respond_with 200
        
        response_data = json_response
        
        expect(response_data.mode).to eq "learning"
        expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
        expect(response_data.due_points).to eq 0
        expect(response_data.total_points).to eq @user.reviews.size
        expect(response_data.points.count).to eq Constants.number_of_new_points_to_learn
        
        assert_returned_point_data(response_data.points.first)
        
      end
      
    end
    
    context "there are no due skills and there are no new points to learnt" do
      
      before :each do
        
        @user.has_reviews(Point.all.map{ |point| {point_id: point.id} }, :assoc)
        Review.all.each do |review|
          review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill}})
        end
        
        @user.review_skills.update_all({
                                       effectively_reviewed_times: 1,
                                       review_due_date: Date.today + 20.days,
                                       last_reviewed_date: Date.today - 2.days
                                    });
        
        get :init_review
        
      end
      
      it "returns correct data" do
        
        should respond_with 200
        
        response_data = json_response
        
        expect(response_data.mode).to eq "reviewing_early"
        expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
        expect(response_data.due_points).to eq 0
        expect(response_data.total_points).to eq @user.reviews.size
        expect(response_data.points.count).to eq Constants.number_of_skills_for_reviewing
        
        assert_returned_point_data(response_data.points.first)
        
      end
      
    end
    
  end
  
  describe "GET #process_review" do
    
    context "current mode is reviewing" do
      
      before :each do
          
        @review1, @review2 = @user.has_2_reviews(:assoc).belongs_to Point.limit(2).to_a
        
        @spelling_1, @pronouncing_1, @translating_1 = @review1.has_review_skills([
          {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
          {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
          {skill: ReviewSkill::SKILLS.fetch(:translating)},
        ], :assoc)
        
        @spelling_2, @pronouncing_2, @translating_2 = @review2.has_review_skills([
          {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
          {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
          {skill: ReviewSkill::SKILLS.fetch(:translating)},
        ], :assoc)
        
      end

      context "there will still be due skills after review data is processed" do
                
        it "return correct data" do
                
          @review_data = [
            {'skill_id' => @spelling_1.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @translating_2.id, 'reminded_times' => 0, 'is_mastered' => false},
          ]
          
          post :process_review, mode: 'reviewing', reminded_times: @review_data
        
          should respond_with 200
          
          response_data = json_response
          
          process_review_result = response_data.process_review_result
          
          expect(process_review_result.score_change).not_to be nil
          expect(process_review_result.level_changed).not_to be nil
          expect(process_review_result.overcome_friends).not_to be nil
          expect(process_review_result.action_id).not_to be nil
          
          @user.reload
          expect(response_data.around_levels).to eq nil
          expect(response_data.score).to eq @user.score
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.learn_points).to eq nil
          expect(response_data.points.count).to eq Constants.number_of_skills_for_reviewing
          expect(response_data.new_points).to eq []
          
          assert_returned_point_data(response_data.points.first)
        
        end
      
        it "returns around levels if current level changes" do
          
          @review_data = [
            {'skill_id' => @spelling_1.id, 'reminded_times' => 0, 'is_mastered' => false}, # + 1 score after being processed
            {'skill_id' => @pronouncing_2.id, 'reminded_times' => 0, 'is_mastered' => false}, # + 1 score after being processed
          ]
          
          @user.update_attributes score: @user.level.highest_score - 1
          
          post :process_review, mode: 'reviewing', reminded_times: @review_data
          
          expect(json_response.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          
        end
      
      end
    
      context "there will be no due skills after review data is processed" do
      
        before :each do
          
          @review_data = [
            {'skill_id' => @spelling_1.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @pronouncing_1.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @translating_1.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @spelling_2.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @pronouncing_2.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => @translating_2.id, 'reminded_times' => 0, 'is_mastered' => false},
          ]
          
        end
        
        it "return correct data" do
          
          post :process_review, mode: 'reviewing', reminded_times: @review_data
        
          should respond_with 200
          
          response_data = json_response
          
          process_review_result = response_data.process_review_result
          
          expect(process_review_result.score_change).not_to be nil
          expect(process_review_result.level_changed).not_to be nil
          expect(process_review_result.overcome_friends).not_to be nil
          expect(process_review_result.action_id).not_to be nil
          
          @user.reload
          expect(response_data.around_levels).to eq nil
          expect(response_data.score).to eq @user.score
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.learn_points).to eq nil
          expect(response_data.points).to eq []
          expect(response_data.new_points.count).to eq Constants.number_of_new_points_to_learn
          
          assert_returned_point_data(response_data.new_points.first)
        
        end
      
        it "returns around levels if current level changes" do
          
          @user.update_attributes score: @user.level.highest_score - 1
          
          post :process_review, mode: 'reviewing', reminded_times: @review_data
          
          expect(json_response.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          
        end
      
      end
    
    end
    
    context "current mode is learning" do
      
      context "there will still be new points to learn after learning data is processed" do
      
        before :each do
          
          @point1, @point2 = Point.limit(2)
          
          @learning_data = [
            {'point_id' => @point1.id, 'skill_symbol' => 'spelling', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point1.id, 'skill_symbol' => 'pronouncing', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point1.id, 'skill_symbol' => 'grammar', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point1.id, 'skill_symbol' => 'translating', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point2.id, 'skill_symbol' => 'spelling', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point2.id, 'skill_symbol' => 'pronouncing', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point2.id, 'skill_symbol' => 'grammar', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point2.id, 'skill_symbol' => 'translating', 'reminded_times' => '1', 'is_mastered' => false}
          ]
          
        end
        
        it "returns correct data" do
          
          post :process_review, mode: 'learning', reminded_times: @learning_data
        
          should respond_with 200
          
          response_data = json_response
          
          process_review_result = response_data.process_review_result
          
          expect(process_review_result.added_score).not_to be nil
          expect(process_review_result.level_changed).not_to be nil
          expect(process_review_result.overcome_friends).not_to be nil
          expect(process_review_result.action_id).not_to be nil
          
          @user.reload
          expect(response_data.around_levels).to eq nil
          expect(response_data.score).to eq @user.score
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.learn_points).to eq nil
          expect(response_data.points).to eq []
          expect(response_data.new_points.count).to eq Constants.number_of_new_points_to_learn
          
          assert_returned_point_data(response_data.new_points.first)
          
        end
        
        it "returns around levels if current level changes" do
          
          @user.update_attributes score: @user.level.highest_score - 1
          
          post :process_review, mode: 'learning', reminded_times: @learning_data
          
          expect(json_response.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          
        end
      
      end
    
      context "there will be no new points to learn after learning data is processed" do
      
        before :each do
          
          @user.has_3_reviews(:assoc).belongs_to(Point.order('id').limit(3).to_a)
          Review.all.each do |review|
            review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill, review_due_date: today + 3.days}})
          end
        
          @point4, @point5 = Point.offset(3).limit(2)
          
          Point.all.offset(5).destroy_all
          
          @learning_data = [
            {'point_id' => @point4.id, 'skill_symbol' => 'spelling', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point4.id, 'skill_symbol' => 'pronouncing', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point4.id, 'skill_symbol' => 'grammar', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point4.id, 'skill_symbol' => 'translating', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point5.id, 'skill_symbol' => 'spelling', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point5.id, 'skill_symbol' => 'pronouncing', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point5.id, 'skill_symbol' => 'grammar', 'reminded_times' => '1', 'is_mastered' => false},
            {'point_id' => @point5.id, 'skill_symbol' => 'translating', 'reminded_times' => '1', 'is_mastered' => false}
          ]
          
        end
        
        it "returns correct data" do
          
          post :process_review, mode: 'learning', reminded_times: @learning_data
        
          should respond_with 200
          
          response_data = json_response
          
          process_review_result = response_data.process_review_result
          
          expect(process_review_result.added_score).not_to be nil
          expect(process_review_result.level_changed).not_to be nil
          expect(process_review_result.overcome_friends).not_to be nil
          expect(process_review_result.action_id).not_to be nil
          
          @user.reload
          expect(response_data.around_levels).to eq nil
          expect(response_data.score).to eq @user.score
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.learn_points).to eq nil
          expect(response_data.points.count).to eq Constants.number_of_skills_for_reviewing
          expect(response_data.new_points).to eq []
          
          assert_returned_point_data(response_data.points.first)
          
        end
        
        it "returns around levels if current level changes" do
          
          @user.update_attributes score: @user.level.highest_score - 1
          
          post :process_review, mode: 'learning', reminded_times: @learning_data
          
          expect(json_response.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          
        end
      
      end
      
    end
    
    context "current mode is reviewing_early" do
      
      context "there will still be new points to learn after learning data is processed" do
      
        before :each do
          
          number_of_points = 5
          
          @user.has_3_reviews(:assoc).belongs_to(Point.limit(number_of_points).to_a)
          Review.all.each do |review|
            review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill, review_due_date: today + 5.days}})
          end
          
          Point.offset(number_of_points).destroy_all
          
          skill1, skill2, skill3, skill4 = @user.review_skills.limit(4).to_a
          
          @review_data = [
            {'skill_id' => skill1.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => skill2.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => skill3.id, 'reminded_times' => 0, 'is_mastered' => false},
            {'skill_id' => skill4.id, 'reminded_times' => 0, 'is_mastered' => false},
          ]
          
        end
        
        it "returns correct data" do
          
          post :process_review, mode: 'reviewing_early', reminded_times: @review_data
        
          should respond_with 200
          
          response_data = json_response
          
          process_review_result = response_data.process_review_result
          
          expect(process_review_result.score_change).not_to be nil
          expect(process_review_result.level_changed).not_to be nil
          expect(process_review_result.overcome_friends).not_to be nil
          expect(process_review_result.action_id).not_to be nil
          
          @user.reload
          expect(response_data.around_levels).to eq nil
          expect(response_data.score).to eq @user.score
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.learn_points).to eq nil
          expect(response_data.points.count).to eq Constants.number_of_skills_for_reviewing
          expect(response_data.new_points).to eq []
          
          assert_returned_point_data(response_data.points.first)
          
        end
        
        it "returns around levels if current level changes" do
          
          @user.update_attributes score: @user.level.highest_score - 1
          
          post :process_review, mode: 'reviewing_early', reminded_times: @review_data
          
          expect(json_response.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          
        end
      
      end
    
    end
    
  end
  
  describe "GET #load_points_being_reivewed" do
    
    before :each do
      @user.belongs_to_level Level.second
    end
    
    context "there is no skills in the requested skill that is reviewed today" do
      
      context "current review mode is learning" do
        
        it "returns correct data" do
        
          point1, point2 = Point.limit(2).to_a
          
          skills = [
            [point1.id, 'spelling'], [point1.id, 'pronouncing'], [point1.id, 'grammar'], [point1.id, 'translating'],
            [point2.id, 'spelling'], [point2.id, 'pronouncing'], [point2.id, 'grammar'], [point2.id, 'translating']
          ]
          
          get :load_points_being_reivewed, mode: 'learning', skills: skills
          
          should respond_with 200
          
          response_data = json_response
          
          expect(response_data.mode).to eq "learning"
          expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          expect(response_data.due_points).to eq 0
          expect(response_data.total_points).to eq @user.reviews.size
          expect(response_data.points.map(&:id)).to eq [point1.id, point2.id]
          
          assert_returned_point_data(response_data.points.first)
          
        end
        
      end
      
      context "current review mode is reviewing or reviewing_early" do
        
        before :each do
          
          point1, point2 = Point.limit(2).to_a
          
          @review1, @review2 = @user.has_2_reviews(:assoc).belongs_to [point1, point2]
          
          @spelling_1, @pronouncing_1, @translating_1 = @review1.has_review_skills([
            {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
            {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
            {skill: ReviewSkill::SKILLS.fetch(:translating)},
          ], :assoc)
          
          @spelling_2, @pronouncing_2, @translating_2 = @review2.has_review_skills([
            {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
            {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
            {skill: ReviewSkill::SKILLS.fetch(:translating)},
          ], :assoc)
          
          @skills = [
            [point1.id, 'spelling'],
            [point1.id, 'pronouncing'],
            [point2.id, 'spelling'],
            [point2.id, 'translating'],
          ]
          
        end
        
        context "current review mode is reviewing" do
          
          it "returns correct data" do
          
            get :load_points_being_reivewed, mode: 'reviewing', skills: @skills
            
            should respond_with 200
            
            response_data = json_response
            
            expect(response_data.mode).to eq "reviewing"
            expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
            expect(response_data.due_points).to eq @user.number_of_due_points
            expect(response_data.total_points).to eq @user.reviews.size
            expect(response_data.points.map{|point| [point.id, point.reviewed_skill] }).to eq @skills
            
            assert_returned_point_data(response_data.points.first)
            
          end
          
        end
        
        context "current review mode is reviewing_early" do
          
          it "returns correct data" do
          
            get :load_points_being_reivewed, mode: 'reviewing_early', skills: @skills
            
            should respond_with 200
            
            response_data = json_response
            
            expect(response_data.mode).to eq "reviewing_early"
            expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
            expect(response_data.due_points).to eq @user.number_of_due_points
            expect(response_data.total_points).to eq @user.reviews.size
            expect(response_data.points.map{|point| [point.id, point.reviewed_skill] }).to eq @skills
            
            assert_returned_point_data(response_data.points.first)
            
          end
          
        end
            
      end
      
    end
    
    context "there is no skills in the requested skill that is reviewed today" do
      
      it "returns correct status code" do
        
        point1, point2 = Point.limit(2).to_a
          
        @review1, @review2 = @user.has_2_reviews(:assoc).belongs_to [point1, point2]
        
        @spelling_1, @pronouncing_1, @translating_1 = @review1.has_review_skills([
          {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
          {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
          {skill: ReviewSkill::SKILLS.fetch(:translating)},
        ], :assoc)
        
        @spelling_2, @pronouncing_2, @translating_2 = @review2.has_review_skills([
          {skill: ReviewSkill::SKILLS.fetch(:spelling)},        
          {skill: ReviewSkill::SKILLS.fetch(:pronouncing)},
          {skill: ReviewSkill::SKILLS.fetch(:translating)},
        ], :assoc)
        
        @skills = [
          [point1.id, 'spelling'],
          [point1.id, 'pronouncing'],
          [point2.id, 'spelling'],
          [point2.id, 'translating'],
        ]
        
        @spelling_1.update_attributes last_reviewed_date: today, review_due_date: today + 10.days
        
        get :load_points_being_reivewed, mode: 'any', skills: @skills
        
        should respond_with 409
        
      end
      
    end
    
    describe "GET load_points_of_lesson_for_previewing" do
      
      context "limit param is not set" do
      
        it "returns correct data" do
          
          @user.belongs_to_level Level.second
          
          lesson = Lesson.first
          
          get :load_points_of_lesson_for_previewing, lesson_id: lesson.id
          
          should respond_with 200
          
          response_data = json_response
          
          expect(response_data.mode).to eq "learning"
          expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.total_points).to eq @user.reviews.size
          expect(response_data.points.map(&:id).sort).to eq lesson.points.map(&:id)
          
          assert_returned_point_data(response_data.points.first)
          
        end
        
      end
      
      context "limit param is set" do
      
        it "returns correct data" do
          
          @user.belongs_to_level Level.second
          
          lesson = Lesson.first
          
          limit = 2
          
          get :load_points_of_lesson_for_previewing, lesson_id: lesson.id, limit: limit
          
          should respond_with 200
          
          response_data = json_response
          
          expect(response_data.mode).to eq "learning"
          expect(response_data.around_levels.map(&:id)).to eq Level.first(3).map(&:id)
          expect(response_data.due_points).to eq @user.number_of_due_points
          expect(response_data.total_points).to eq @user.reviews.size
          expect(response_data.points.count).to eq limit
          
          assert_returned_point_data(response_data.points.first)
          
        end
        
      end
      
    end
    
  end
  
  def assert_returned_point_data(point)
    
    expect(point.reviewed_skill).not_to be nil
    expect(point.skill_id).not_to be nil
    expect(point.id).not_to be nil
    expect(point.sound_id).not_to be nil
    expect(point.lesson_id).not_to be nil
    expect(point.content).not_to be nil
    expect(point.split_content).not_to be nil
    expect(point.pronunciation).not_to be nil
    expect(point.google_search_key).not_to be nil
    expect(point.point_type).not_to be nil
    expect(point.meaning).not_to be nil
    expect(point.is_valid).not_to be nil
    expect(point.is_private).not_to be nil
    
    expect(point.sound).not_to be nil
    expect(point.sound.id).not_to be nil
    expect(point.sound.updated_at).not_to be nil
    expect(point.sound.has_data).not_to be nil
    
    expect(point.main_example).not_to be nil
    expect(point.main_example.id).not_to be nil
    expect(point.main_example.sound_id).not_to be nil
    expect(point.main_example.content).not_to be nil
    expect(point.main_example.meaning).not_to be nil
    
    expect(point.main_example.sound).not_to be nil
    expect(point.main_example.sound.id).not_to be nil
    expect(point.main_example.sound.updated_at).not_to be nil
    expect(point.main_example.sound.has_data).not_to be nil
    
    expect(point.main_example.alternatives).not_to be nil
    expect(point.main_example.alternatives.count).to be > 0
    expect(point.main_example.alternatives.first.content).not_to be nil
    
    expect(point.question).not_to be nil
    expect(point.question.id).not_to be nil
    expect(point.question.question_type).not_to be nil
    expect(point.question.content).not_to be nil
    expect(point.question.answer).not_to be nil
    expect(point.question.right_answer_id).not_to be nil
    expect(point.question.answers).not_to be nil
    expect(point.question.answers.count).to be > 0
    expect(point.question.answers.first.id).not_to be nil
    expect(point.question.answers.first.content).not_to be nil

  end
  
  def populate_associated_objects_for_points
    
    Point.all.to_a.each_has_3_examples.each_has_4_questions
    Point.all.to_a.make_sound{ |point, sound_attrs|
      sound_attrs[:for_content] = point.content
    }
    Point.all.to_a.make_main_example(factory: :example) do |point, example_attributes|
      example_attributes[:point_id] = point.id
      example_attributes[:is_main] = true
      example_attributes[:sound_id] = Sound.one(factory: [:sound, for_content: example_attributes[:content]]).id
    end
    Example.all.to_a.each_has_2_alternatives(factory: :example_alternative)
    
    Question.all.each do |question|
      question.send "has_#{rand(1..3)}_answers"
    end
           
    Question.all.to_a.make_right_answer(factory: :answer) do |question, answer_attributes|
      answer_attributes[:question_id] = question.id
      answer_attributes[:content] = 'Choose me!'
    end
    
  end
  
end