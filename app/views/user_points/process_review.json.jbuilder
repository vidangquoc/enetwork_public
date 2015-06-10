json.status "ok"
json.compliment @compliment
json.due_points @number_of_due_points
json.points @points_to_review, partial: 'points/point', as: :point
