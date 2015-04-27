module UserPointsHelper
  def review_modes
    [['EN => VI', UserPoint::REVIEW_MODES[:en_vi]], ['VI => EN', UserPoint::REVIEW_MODES[:vi_en]]]  
  end
  def number_of_points
    if Rails.env.test?
      (1..100).map{|i| [i, i]}
    else
      [
        [5,  '05 câu'],
        [10, '10 câu'],
        [15, '15 câu'],
        [20, '20 câu']
      ]
    end
  end
end
