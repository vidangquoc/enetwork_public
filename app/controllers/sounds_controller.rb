class SoundsController < ApplicationController
  
  skip_before_filter :authenticate
  caches_page :show
  
  def show    
    @sound = Sound.find(params[:id])
    respond_to do |format|
      format.mp3 { send_data @sound.mp3, :type => 'audio/mpeg', :disposition => 'inline' }
      format.ogg { send_data @sound.ogg, :type => 'audio/ogg', :disposition => 'inline' }
    end
  end
  
end
