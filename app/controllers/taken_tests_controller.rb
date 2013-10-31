class TakenTestsController < ApplicationController

  def pre_test
    @allowed_to_take_test = current_user.can_take_test?
  end
   
  def test
          
      if test_in_progress?
                
        @test = TakenTest.find(get_test_id)
                
      else
        
        if user_can_take_test_today?
        
          @test = TakenTest.create( user_id: current_user.id, lesson_id: current_user.current_lesson.id )
          @test.items_from_questions Question.for_lesson_test(current_user.current_lesson)      
          store_test_id(@test.id)
        
        else
      
          redirect_to pre_test_path and return
          
        end
                      
      end
      
      @questions = @test.questions.includes(:answers).to_a
      
      @time_left = get_time_left(@test.allowed_time)
              
  end  
     
  def submit
    
    if test_in_progress?
       
      @test = TakenTest.find(get_test_id)
      @test.update_attributes( test_params.merge(:finished => true) )
          
      if @test.passed?
        current_user.add_points_of_current_lesson
        current_user.advance_to_next_active_lesson
        flash_test_passed
      else
        flash_test_failed
      end
      
      cleanup_session
      
    end
    
    redirect_to root_path
    
  end
  
  private
  
  def flash_test_passed
    flash[:info] = wrap_message_with_tag( t('test_passed_notice'), 'span', 'test_passed_notice' )
  end
  
  def flash_test_failed
    flash[:info] = wrap_message_with_tag( t('test_failed_notice'), 'span', 'test_failed_notice' )
  end
  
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
  
  def clear_test_id
    session['test_id'] = nil
  end
  
  def get_time_left(test_allowed_time)
    
    expire_time = session['test_expire_timestamp']
    
    if expire_time.nil?
      expire_time = (Time.now + test_allowed_time.seconds).to_i
      session['test_expire_timestamp'] = expire_time
    end
    
    seconds_left = expire_time - Time.now.to_i
    
    [seconds_left/60, seconds_left%60]
    
  end  
  
  def clear_test_expire_time
    session['test_expire_timestamp'] = nil
  end
  
  def cleanup_session
    clear_test_id
    clear_test_expire_time
  end
  
  def test_in_progress?
    ! get_test_id.nil?
  end
  
  def user_can_take_test_today?
    current_user.can_take_test? == true
  end
  
end
