class PointsController < ApplicationController
  
  def create
    
    attributes = point_params
    
    add_more_attributes_to_prevent_failed_validation(attributes)
    
    @point = Point.new(attributes)
    
    @point.lesson_id = -1
    
    if @point.valid?
      ActiveRecord::Base.transaction do
        @point.save
        @point.main_example.update_attribute :point_id, @point.id
        render json: {message: "Đã thêm từ"}
      end
    else
      error_keys = [:content, :point_type, :meaning, :"main_example.content", :"main_example.meaning"]
      render json: {message: get_first_error_message(@point.errors.messages, error_keys)}, status: :unprocessable_entity 
    end
    
  end
  
  def types
    render json: Point::POINT_TYPES  
  end
  
  private
  
  def point_params
    params.require(:point).permit(:content, :point_type, :meaning, :pronunciation, :main_example_attributes => [:content, :meaning])
  end
  
  def add_more_attributes_to_prevent_failed_validation(attributes)
    
    attributes[:lesson_id] = -1
    
    attributes[:main_example_attributes][:point_id] = -1
    
    attributes[:main_example_attributes][:grammar_point_id] = -1
    
  end
  
end
