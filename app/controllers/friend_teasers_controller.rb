class FriendTeasersController < ApplicationController

  def index
    render json: FriendTeaser.where(is_active:true).limit(5).order('selected_times DESC')
  end
  
end
