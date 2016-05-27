current_score = 0
Level.all.each do |level|
  score = ((2.0392*level.id**2 + 7.9608)*40).floor
  raise "Ivalid level id#{level.id}" if (score <= current_score)
  level.update_attribute :highest_score, score
end
