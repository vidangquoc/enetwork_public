class ArticlesController < ApplicationController

  # GET /articles/1
  def show
    render json: Article.find(params[:id])
  end
  
end
