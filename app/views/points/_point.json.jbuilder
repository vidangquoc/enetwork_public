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

if(get_main_example rescue true)

  json.main_example do
  
    if point.main_example
    
      json.id point.main_example.id
      json.sound_id point.main_example.sound_id
      json.content point.main_example.content
      json.meaning point.main_example.meaning
      
      json.sound do |sound|
      
        if  point.main_example.sound
          json.id point.main_example.sound.id
          json.updated_at point.main_example.sound.updated_at
        end
        
      end
    
    end
    
  end
  
end  
  
