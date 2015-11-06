# encoding: utf-8

class ImageOfBelovedUploader < BaseUploader
   
  process :crop_and_resize
    
  private
  
  def crop_and_resize
    
    manipulate! do |image|
      
      model.image_of_beloved_ready = false
      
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
