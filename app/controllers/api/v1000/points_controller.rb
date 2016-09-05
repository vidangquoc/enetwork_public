module Api;module V1000

  class PointsController < BaseController
    
    caches_page :types
    
    def index
      number_of_items = params[:number_of_items].to_i
      page = params[:page].to_i
      @points = Point.includes_for_search_by_user.
                search_by_user(current_user.id, search_in: params[:search_in].to_sym, content: params[:content])
                .order('content ASC, point_type ASC').offset((page - 1)*number_of_items).limit(number_of_items).to_a
      
      render template: "api/points/points.json"
    end
    
    def create
      
      point = Point.build_by_user_with_example(current_user.id, point_params)
      
      if point.valid?
        Point.save_by_user_with_example(current_user.id, point)
        render json: {message: "Đã thêm từ"}
      else
        render json: point.errors.messages, status: :unprocessable_entity
      end
      
    end
    
    def edit
      @point = Point.find(params[:id])
      render template: "api/points/point.json"
    end
    
    def update
      
      point = Point.find(params[:id])
      
      render json: {message: 'Bạn không được phép cập nhật mục này!'}, status: :unauthorized and return if point.adding_user_id != current_user.id
      
      point.main_example.attributes = point_params.slice(:main_example_attributes).values[0]
      
      point.attributes = point_params.except!(:main_example_attributes)
      
      if point.valid?
        point.save!
        render json: {message: "Đã cập nhật"}
      else
        render json: point.errors.messages, status: :unprocessable_entity 
      end
      
    end
    
    def destroy
      
      point = Point.find(params[:id])
      
      render json: {message: 'Bạn không được phép xóa mục này!'}, status: :unauthorized and return if point.adding_user_id != current_user.id
      
      point.destroy
      
      render json: {}
    
    end
    
    def types
      render json: Point::POINT_TYPES  
    end
    
    private
    
    def point_params
      params.require(:point).permit(:content, :point_type, :meaning, :pronunciation, :main_example_attributes => [:content, :meaning])
    end
    
  end

end;end