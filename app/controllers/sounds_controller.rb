class SoundsController < ApplicationController
  
  skip_before_filter :authenticate
  caches_page :show
  
  def show
    expires_in 100.years, public: true
    @sound = Sound.find_by(id: params[:id], updated_at: Time.at(params[:version].to_i).to_datetime.utc.to_s(:db))
    respond_to do |format|
      format.mp3 { send_data @sound.mp3, :type => 'audio/mpeg', :disposition => 'inline' }
      format.ogg { send_data @sound.ogg, :type => 'audio/ogg', :disposition => 'inline' }
    end
  end
  
end
