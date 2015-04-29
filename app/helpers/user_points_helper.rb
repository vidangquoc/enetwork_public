module UserPointsHelper
  def review_modes
    [['EN => VI', UserPoint::REVIEW_MODES[:en_vi]], ['VI => EN', UserPoint::REVIEW_MODES[:vi_en]]]  
  end  
end
