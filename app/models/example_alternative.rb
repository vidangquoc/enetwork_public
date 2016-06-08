class ExampleAlternative < ActiveRecord::Base
  
  belongs_to :example
  
  validates :example_id, {
    :presence => true
  }
  
  validates :content, {
    :presence => true
  }
  
  def mark_for_destruction=(value)    
    mark_for_destruction() if value.to_i == 1
  end
  
end
