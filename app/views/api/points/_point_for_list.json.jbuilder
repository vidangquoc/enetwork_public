json.id point.id
json.sound_id point.sound_id
json.content point.content
json.pronunciation point.pronunciation
json.point_type point.point_type
json.meaning point.meaning
json.is_in_bag point.is_in_bag == 0 ? false : true rescue false
json.adding_user_id (point.adding_user_id || -1)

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
        
  end
  
end