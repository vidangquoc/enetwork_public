# encoding: utf-8

class AvatarUploader < CarrierWave::Uploader::Base
 
  #include CarrierWave::RMagick
  include CarrierWave::MiniMagick

  # Choose what kind of storage to use for this uploader:
  storage :file
  # storage :fog
   
  def store_dir
    "system/uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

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

  # Add a white list of extensions which are allowed to be uploaded. 
  def extension_white_list
    %w(jpg jpeg gif png)
  end

  # Override the filename of the uploaded files:
  # Avoid using model.id or version_name here, see uploader/store.rb for details.
  # def filename
  #   "something.jpg" if original_filename
  # end

end
