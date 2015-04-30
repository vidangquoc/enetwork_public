json.status "ok"
json.compliment @compliment
json.due_points @number_of_due_points
json.points @points_to_review do |point|
  json.id point.id
  json.sound_id point.sound_id
  json.content point.content
  json.meaning point.meaning
  json.main_example point.main_example, :id, :sound_id, :content, :meaning
end
