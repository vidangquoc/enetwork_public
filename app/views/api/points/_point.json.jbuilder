json.reviewed_skill "#{point.reviewed_skill rescue nil}"
json.skill_id "#{point.skill_id rescue nil}"

json.cache! point do

  json.id point.id
  json.sound_id point.sound_id
  json.lesson_id point.lesson_id
  json.content point.content
  json.split_content point.split_content
  json.pronunciation point.pronunciation
  json.google_search_key point.google_search_key
  json.point_type point.point_type
  json.meaning point.meaning
  json.is_valid point.is_valid
  json.is_private point.is_private
  
  if point.sound
    json.sound do
      json.id point.sound.id
      json.updated_at point.sound.updated_at
      json.has_data point.sound.mp3.nil? ? false : true
    end
  end
  
  if point.main_example
  
    json.main_example do
    
      json.id point.main_example.id
      json.sound_id point.main_example.sound_id
      json.content point.main_example.content
      json.meaning point.main_example.meaning
      
      json.sound do
      
        if  point.main_example.sound
          json.id point.main_example.sound.id
          json.updated_at point.main_example.sound.updated_at
          json.has_data point.main_example.sound.mp3.nil? ? false : true
        end
        
      end
      
      #json.grammar_point do
      #  if point.main_example.grammar_point
      #    json.lesson_id point.main_example.grammar_point.lesson_id
      #  end
      #end
      
      json.alternatives point.main_example.alternatives.to_a do |alternative|
        json.content alternative.content
      end
    
    end
    
  end
  
  
  if point.first_valid_question
    json.question do
      json.id point.first_valid_question.id
      json.question_type point.first_valid_question.question_type
      json.content point.first_valid_question.content
      json.answer point.first_valid_question.answer
      json.right_answer_id point.first_valid_question.right_answer_id
      json.answers point.first_valid_question.answers do |answer|
        json.id answer.id
        json.content answer.content
      end
    end
  end

end