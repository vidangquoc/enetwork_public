class ExampleAlternative < ActiveRecord::Base
  
  belongs_to :example
  
  validates :example_id, {
    :presence => true
  }
  
  validates :content, {
    :presence => true
  }
  
end
