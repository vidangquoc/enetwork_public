require 'spec_helper_1.0.0'

describe Api::ReviewsController do
  
  render_views
  
  describe "GET #init_review" do
    
    before :each do
      
      3.Levels
      @user = User.one
      @user.belongs_to Level.second
      sign_in @user
      
    end
    
    context "there are due skills" do
    
      before :each do
        
        @user.has_10_reviews(:assoc).belongs_to(10.Points)
        Review.all.each do |review|
          review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill}})
        end
        
        populate_associated_objects_for_points
      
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
        
        3.Lessons.belongs_to(2.Syllabus).each_has_5_points
        @user.belongs_to_current_lesson Lesson.second
        
        populate_associated_objects_for_points
        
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
        
        3.Lessons.belongs_to(2.Syllabus).each_has_5_points
        @user.belongs_to_current_lesson Lesson.second
        
        @user.has_reviews(Point.all.map{ |point| {point_id: point.id} }, :assoc)
        Review.all.each do |review|
          review.has_review_skills(ReviewSkill::SKILLS.values.map{|skill| {skill: skill}})
        end
        
        @user.review_skills.update_all({
                                       effectively_reviewed_times: 1,
                                       review_due_date: Date.today + 20.days,
                                       last_reviewed_date: Date.today - 2.days
                                    });
        
        populate_associated_objects_for_points
        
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