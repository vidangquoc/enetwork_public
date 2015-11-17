json.id point.id
json.sound_id point.sound_id
json.content point.content
json.pronunciation point.pronunciation
json.point_type point.point_type
json.meaning point.meaning

json.sound do
  if point.sound
    json.id point.sound.id
    json.updated_at point.sound.updated_at   
  end
end

if(get_main_example rescue false)

  json.main_example do
  
    if point.main_example
    
      json.id point.main_example.id
      json.sound_id point.main_example.sound_id
      json.content point.main_example.content
      json.meaning point.main_example.meaning
      
      json.sound do
      
        if  point.main_example.sound
          json.id point.main_example.sound.id
          json.updated_at point.main_example.sound.updated_at
        end
        
      end
      
      json.grammar_point do
        if point.main_example.grammar_point
          json.lesson_id point.main_example.grammar_point.lesson_id
        end
      end
    
    end
    
  end
  
end  

if (get_question rescue false)  
  if point.first_valid_question
    json.question do
      json.id point.first_valid_question.id
      json.content point.first_valid_question.content
      json.right_answer_id point.first_valid_question.right_answer_id
      json.answers point.first_valid_question.answers do |answer|
        json.id answer.id
        json.content answer.content
      end
    end
  end
end

