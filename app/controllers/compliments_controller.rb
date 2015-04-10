class ComplimentsController < ApplicationController
  
  def one
        
    compliment = Compliment.find_compliment(
                                for_task: params[:for_task],
                                for_gender: current_user.gender,
                                for_correctness_percentage: params[:for_correctness_percentage],
                                from: (current_user.relationship_to_beloved.blank? ? 'system' : current_user.relationship_to_beloved ),
                              )
    
    render json: compliment
    
  end
  
end
