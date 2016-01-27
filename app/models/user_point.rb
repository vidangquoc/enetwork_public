class UserPoint < ActiveRecord::Base  
    
  belongs_to :user
  belongs_to :point
  
  scope :due, ->{where ['review_due_date <= ?', Date.today]}
  
  scope :undue, ->{where ['review_due_date > ?', Date.today]}
    
  #def review_priority
  #               
  #  if due?
  #    return 1000000 + effectively_reviewed_times*1000 + reviewed_times    # priority: 1
  #  end
  #  
  #  if new?
  #    return 2000000                                                   # priority: 2
  #  end
  #  
  #  if not_due?
  #    return 3000000 + effectively_reviewed_times*1000 + reviewed_times    # priority: 3
  #  end
  #  
  #  if reviewed_today?      
  #    return 4000000 + reviewed_times    # priority: 4
  #  end
  #                                 
  #  raise InvalidPointStatus, 'There is a point with invalid status, point status can only be new, due, not_due or reviewed_today'
  #
  #end
  
  def process_review(reminded_times)
    effectively_reviewed_times_change = update_effectively_reviewed_times(reminded_times)    
    update_review_due_date
    increase_reviewed_times
    update_last_reviewed_date
    update_reminded_times(reminded_times)
    effectively_reviewed_times_change
  end  
  
  def update_effectively_reviewed_times(reminded_times)
    
    old_effectively_reviewed_times = self.effectively_reviewed_times
    
    if last_reviewed_date.nil? || last_reviewed_date < Date.today
      
      if (reminded_times == 0 or reminded_times == 1)
        
        self.effectively_reviewed_times += 1
        
      elsif (reminded_times == 2)
        
        self.effectively_reviewed_times = 1 if self.effectively_reviewed_times == 0
        self.effectively_reviewed_times = 2 if self.effectively_reviewed_times > 2
        
      elsif (reminded_times >= 3)
          
        self.effectively_reviewed_times = 1
        
      end
          
    end
    
    score_change = if old_effectively_reviewed_times <= 10 && self.effectively_reviewed_times <=10
      self.effectively_reviewed_times - old_effectively_reviewed_times
    elsif old_effectively_reviewed_times > 10 && self.effectively_reviewed_times > 10
      0
    elsif old_effectively_reviewed_times <= 10 && self.effectively_reviewed_times > 10
      10 - old_effectively_reviewed_times
    elsif old_effectively_reviewed_times > 10 && self.effectively_reviewed_times <= 10
      self.effectively_reviewed_times - 10
    end
    
    if score_change > 7
      Log.bug("Score change: #{score_change}")
      Log.bug("Reminded times: #{reminded_times}")
      Log.bug("old_effectively_reviewed_times: #{old_effectively_reviewed_times}")
      Log.bug(self.inspect)
    end
    
    score_change
        
  end  
  
  def update_review_due_date()
    self.review_due_date = Date.today + 2**(effectively_reviewed_times + 1)
  end
  
  def increase_reviewed_times()
    self.reviewed_times += 1    
  end
  
  def update_last_reviewed_date()
    self.last_reviewed_date = Date.today    
  end   
  
  def update_reminded_times(reminded_times)
    self.reminded_times += reminded_times
  end
  
  private
   
  def new?    
    review_due_date.nil?
  end   
  
  def due?
    ( !new? ) && review_due_date <= Date.today
  end   
     
  #def not_due?
  #  ( !new? ) && review_due_date > Date.today && last_reviewed_date < Date.today
  #end
  #
  #def reviewed_today?
  #  ( !new? ) && last_reviewed_date == Date.today
  #end
   
end

#class InvalidPointStatus < Exception
#end
