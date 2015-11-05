require 'spec_helper'

describe UserPoint do
  
  describe 'validations' do                                
    
  end
  
  describe "methods:" do
    
    before :each do
      @user_point = UserPoint.one
    end
    
    describe 'update_effectively_reviewed_times:' do
                 
      context 'reminded_times is 0 or 1:' do
          
        it 'increases effectively_reviewed_times by 1' do
          (0..1).each do |reminded_times|            
            expect { @user_point.update_effectively_reviewed_times(reminded_times) }.to change(@user_point, :effectively_reviewed_times).by(1)
          end
        end
        
      end
      
      context 'reminded_times is 2:' do
        
        before :each do
          @reminded_times = 2
        end
        
        it 'sets effectively_reviewed_times to 1 if effectively_reviewed_times is 0' do
          @user_point.effectively_reviewed_times = 0
          expect { @user_point.update_effectively_reviewed_times( @reminded_times ) }.to change(@user_point, :effectively_reviewed_times).to(1)          
        end
        
        it 'keeps effectively_reviewed_times unchange if effectively_reviewed_times is 1 or 2' do
          (1..2).each do |effectively_reviewed_times|
            @user_point.effectively_reviewed_times = effectively_reviewed_times
            expect { @user_point.update_effectively_reviewed_times( @reminded_times ) }.not_to change(@user_point, :effectively_reviewed_times)
          end
        end
        
        it 'sets effectively_reviewed_times to 2 if effectively_reviewed_times is greater than 2' do
          (3..10).each do |effectively_reviewed_times|            
            @user_point.effectively_reviewed_times = effectively_reviewed_times
            expect { @user_point.update_effectively_reviewed_times( @reminded_times ) }.to change(@user_point, :effectively_reviewed_times).to(2)            
          end
        end
        
      end
      
      context 'reminded_times is greater than 3:' do
        it 'sets effectively_reviewed_times to 1' do
          (3..10).each do |reminded_times|            
            @user_point.effectively_reviewed_times = 10            
            expect { @user_point.update_effectively_reviewed_times( reminded_times ) }.to change(@user_point, :effectively_reviewed_times).to(1)                       
          end
        end
      end
      
      context 'last_reviewed_date is today:' do
        it 'keeps effectively_reviewed_times unchange' do
          @user_point.last_reviewed_date = Date.today
          (0..10).each do |reminded_times| 
            expect { @user_point.update_effectively_reviewed_times(reminded_times) }.not_to change(@user_point, :effectively_reviewed_times)
          end
        end
      end
      
      it 'returns the change of effective review times' do
        @user_point.effectively_reviewed_times = 5
        expect(@user_point.update_effectively_reviewed_times(3)).to equal(-4)
      end
      
    end
    
    describe 'update_reminded_times:' do
      
      it 'update reminded_times correctly' do
        (1...10).each do |reminded_times|          
          expect { @user_point.update_reminded_times(reminded_times) }.to change(@user_point, :reminded_times).by(reminded_times)
        end
      end
      
    end
    
    describe 'update_review_due_date:' do
        
      it 'updates review_due_date according to effectively_reviewed_times' do
                           
        effectively_reviewed_times = [1, 2, 3,  4,  5 ]
        review_due_date_from_today = [4, 8, 16, 32, 64]
        
        effectively_reviewed_times.zip(review_due_date_from_today).each do |times, days|         
          @user_point.effectively_reviewed_times = times
          expect {@user_point.update_review_due_date}.to change(@user_point, :review_due_date).to(Date.today + days.days)         
        end
        
      end         
      
    end
    
    describe 'increase_reviewed_times:' do
      
      it 'increases reviewed_times by 1' do        
        expect { @user_point.increase_reviewed_times }.to change(@user_point, :reviewed_times).by(1)        
      end
      
    end
    
    describe 'update_last_reviewed_date:' do
      
      it 'sets last_reviewed_date to current day' do                
        expect { @user_point.update_last_reviewed_date }.to change(@user_point, :last_reviewed_date).to(Date.today)                    
      end
          
    end
        
    describe 'process_review:' do
      
      it 'calls the right methods' do
        allow(@user_point).to receive(:update_effectively_reviewed_times).with(0)
        allow(@user_point).to receive :update_review_due_date
        allow(@user_point).to receive :increase_reviewed_times
        allow(@user_point).to receive :update_last_reviewed_date
        allow(@user_point).to receive(:update_reminded_times).with(0)
        @user_point.process_review(0)
      end
      
      it "returns the change of score" do
        
        @user_point.update_attribute :effectively_reviewed_times, 1
        expect(@user_point.process_review(0)).to be 1
        
        @user_point.update_attributes effectively_reviewed_times: 5, last_reviewed_date: Date.today - 2.days
        expect(@user_point.process_review(3)).to equal(-4)
        
        @user_point.update_attributes effectively_reviewed_times: 11, last_reviewed_date: Date.today - 2.days
        expect(@user_point.process_review(0)).to equal(0)
        
        @user_point.update_attributes effectively_reviewed_times: 10, last_reviewed_date: Date.today - 2.days
        expect(@user_point.process_review(0)).to equal(0)
        
        @user_point.update_attributes effectively_reviewed_times: 11, last_reviewed_date: Date.today - 2.days
        expect(@user_point.process_review(3)).to equal(-9)
        
      end
      
    end       
    
  end
  
end
