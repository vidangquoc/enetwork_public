# encoding: utf-8

class LevelImageUploader < BaseUploader
  
  version :thumb do
    process :resize_to_fit => [50,50]
  end
   
  version :tiny do
    process :resize_to_fill => [20,20]
  end
      
end