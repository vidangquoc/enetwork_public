class BaseUploader < CarrierWave::Uploader::Base
  
  include CarrierWave::MiniMagick

  # Choose what kind of storage to use for this uploader:
  storage :file
  # storage :fog
  
  def store_dir
    "system/uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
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
  def filename
    "#{DateTime.now.to_i}.#{original_filename}" if original_filename.present?
  end
  
  
end