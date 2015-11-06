json.process_review_result @process_review_result
json.around_levels @around_levels
json.score current_user.score
json.compliment @compliment
json.due_points @number_of_due_points
json.points @points_to_review, partial: 'points/point', as: :point
