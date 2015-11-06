# encoding: utf-8

class PointImageUploader < BaseUploader
   
  process :resize_to_fit => [200,200]
      
end