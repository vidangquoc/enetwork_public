class UserActionsController < ApplicationController
  
  def update_teaser
    
    action = UserAction.find(params[:user_action_id])
    
    action.data[:teaser_id] = params[:teaser_id].to_i
    
    action.save
    
    action.pass_friend_teaser_to_notifications
    
    render json: {}
    
  end
  
end
