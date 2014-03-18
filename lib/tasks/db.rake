# coding: UTF-8

namespace :db do
  
  namespace :development do
    
    desc "Load test data to development database"
    
    task :load => :environment do
      
      ActiveRecord::Base.transaction do
        
        Administrator.one
        Administrator.one :factory=>:moderator
        
        puts 'Finish creating admin users'
                             
        10.Lessons.belongs_to 5.Levels
        Lesson.all.to_a.each_has_12_points.each_has_3_grammar_points
        Point.all.to_a.each {|point|
          point.belongs_to FactoryGirl.create :sound, :for_content => point.content #in order for fake sound data to be created
        }
        Point.all.to_a.each_has_3_examples.each_has_4_questions
        Point.all.to_a.each {|point|
          main_example = point.examples.first
          point.update_attribute :main_example_id, main_example.id
          main_example.update_attribute :is_main, true
          main_example.belongs_to FactoryGirl.create :sound, :for_content => "for example #{main_example.id}" #in order for fake sound data to be created
        }
        Example.all.to_a.each do |example|
          example.belongs_to(example.point.lesson.grammar_points.sample, associate: :grammar_point)
        end
        Question.all.to_a.each_has_4_answers
        Question.all.each do |question|
          right_answer = question.answers.sample
          right_answer.update_attribute :content, 'Choose me!'
          question.right_answer = right_answer
          question.save
        end           

        puts 'Finish creating levels'
             
        3.Categories
        Category.serial_update({:name => ['Word','Expression','Grammar Point']})
        category_ids = Category.all.map(&:id)
        Point.all.each {|point| point.update_attribute :category_id, category_ids.sample }
        
        puts 'Finish creating categories'
        
        user = User.one
        user.has_friendships( 20.Users.map {|friend| {friend_id: friend.id} } )
        user2 = User.one
        
        puts 'Finish creating user'
        
        user_ids = User.all.map(&:id)
        10.Invitations.each {|invitation| invitation.update_attribute :sender_id, user2.id }
        
        puts 'Finish creating invitations'
        
        lesson_ids = Lesson.all.map(&:id)
        10.TakenTests.each {|test| test.update_attributes(:user_id => user2.id, :lesson_id => Lesson.first.id) }
        
        puts 'Finish creating taken tests'
      
      end
      
    end
  end
  
  namespace :test do
    
    desc "Clean test database"
    
    task :clean => :test do
      DatabaseCleaner.clean
    end
    
  end
  
end
