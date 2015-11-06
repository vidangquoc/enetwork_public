# encoding: utf-8

class AvatarUploader < BaseUploader
  
  # Provide a default URL as a default if there hasn't been a file uploaded:
  def default_url    
    ActionController::Base.helpers.asset_path("fallback/" + [version_name, "avatar.jpg"].compact.join('_'))
  end
  
  process :resize_to_limit => [600,600]
 
  version :tiny do
    process :resize_to_fill => [50,50]
  end
  
  version :thumb do    
    process :resize_to_fill => [100,100]
  end
  
  version :teaser do    
    process :resize_to_fill => [200,200]
  end  

end
