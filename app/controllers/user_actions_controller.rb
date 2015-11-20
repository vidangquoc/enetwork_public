class UserActionsController < ApplicationController
  
  def update_teaser
    
    action = UserAction.find(params[:user_action_id])
    
    action.data[:teaser_id] = params[:teaser_id]
    
    action.save
    
    render json: {}
    
  end
  
end
