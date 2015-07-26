class BaseUploader < CarrierWave::Uploader::Base
  
  def filename
    "#{DateTime.now.to_i}.#{original_filename}" if original_filename.present?
  end
  
end