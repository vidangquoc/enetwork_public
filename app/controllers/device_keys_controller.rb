class DeviceKeysController < ApplicationController
  
  def create
    
    @device_key = DeviceKey.new(device_key_params)

    if @device_key.save
      render json: @device_key, status: :created
    else
      render json: @device_key.errors, status: :unprocessable_entity
    end
      
  end
  
  private
  
  
  def device_key_params
    params.require(:device_key).permit(:user_id, :platform, :key)
  end
  
end