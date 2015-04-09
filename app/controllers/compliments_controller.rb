class ComplimentsController < ApplicationController
  
  def one
    
    query = Compliment.where(
                              for_task: params[:for_task],
                              for_gender: current_user.gender,
                              from: (current_user.relationship_to_beloved.blank? ? 'system' : current_user.relationship_to_beloved )
                            )
    
    if ! params[:correctness_percentage].blank?
      
      query = query.where for_correctness_level: Compliment.calculate_correctness_level(params[:correctness_percentage].to_i)
      
    end
      
    query = query.order('RAND()')
    
    compliment =  query.first
    
    if !compliment.nil? && !params[:correctness_percentage].blank?
      compliment.content = compliment.content.gsub(/\{percent\}/, params[:correctness_percentage])
    end
    
    render json: compliment
    
  end
  
end
