# encoding: utf-8

class ImageOfBelovedUploader < CarrierWave::Uploader::Base
 
  include CarrierWave::MiniMagick

  # Choose what kind of storage to use for this uploader:
  storage :file
  # storage :fog
   
  def store_dir
    "system/uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  # Provide a default URL as a default if there hasn't been a file uploaded:
  #def default_url    
  #  ActionController::Base.helpers.asset_path("fallback/" + [version_name, "image_of_beloved.jpg"].compact.join('_'))
  #end
      
  process :crop_and_resize
  
  # Add a white list of extensions which are allowed to be uploaded. 
  def extension_white_list
    %w(jpg jpeg gif png)
  end
  
  private
  
  def crop_and_resize
    
    manipulate! do |image|
      
      model.image_of_beloved_ready = false
      
      Lg.debug.log model.image_of_beloved_cropping_data
      
      if ! model.image_of_beloved_cropping_data.nil?
        
        width = model.image_of_beloved_cropping_data[:width].to_i
        height = model.image_of_beloved_cropping_data[:height].to_i
        width_offset = model.image_of_beloved_cropping_data[:x].to_i
        height_offset = model.image_of_beloved_cropping_data[:y].to_i
        
        if width_offset < 0
          width = width + width_offset
          width_offset = 0
        end
        
        if height_offset < 0
          height = height + height_offset
          height_offset = 0          
        end              
        
        max_width = image.width - width_offset
        max_height = image.height - height_offset
        
        height = max_height if height > max_height
        width  = max_width if width > max_width
        
        image.crop("#{width}x#{height}+#{width_offset}+#{height_offset}")
        
        image.resize "#{200}x#{200}"
        
        model.image_of_beloved_ready = true
        
      end
      
      image
      
    end
    
  end

end
