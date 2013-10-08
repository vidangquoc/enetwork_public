class TakenTestsController < ApplicationController

  def new      
  end
   
  def create
    
    @test = TakenTest.create user_id: current_user.id
    @test.items_from_questions Question.for_test(current_user)
    @questions = @test.questions.includes(:answers).to_a
    store_test_id(@test.id)
    
  end
     
  def update      
       
    @test = TakenTest.find(get_test_id)
    @test.update_attributes( test_params.merge(:finished => true) )    
    
    if @test.passed?
      current_user.advance_to_next_level
      flash[:info] = wrap_message_with_tag( t('test_passed_notice'), 'span', 'test_passed_notice' )
    else
      flash[:info] = wrap_message_with_tag( t('test_failed_notice'), 'span', 'test_failed_notice' )
    end
    
    redirect_to root_path
    
  end
  
  private
  
  def test_params
    params.require(:taken_test).permit(:finished).tap do |whitelisted|
      whitelisted[:items_attributes] = params[:taken_test][:items_attributes]
    end      
  end
  
  def store_test_id(test_id)
    session['test_id'] = test_id
  end
  
  def get_test_id
    session['test_id']
  end  
  
end
