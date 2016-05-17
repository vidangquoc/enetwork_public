require 'spec_helper'

describe ReviewSkill do
  
  describe "methods:" do
    
    before :each do
      @review_skill = UserPoint.one
    end
    
    describe 'update_effectively_reviewed_times:' do
                 
      context 'reminded_times is 0 or 1' do
          
        it 'increases effectively_reviewed_times by 1' do
          (0..1).each do |reminded_times|            
            expect { @review_skill.update_effectively_reviewed_times(reminded_times) }.to change(@review_skill, :effectively_reviewed_times).by(1)
          end
        end
        
      end
      
      context 'reminded_times is 2' do
        
        before :each do
          @reminded_times = 2
        end
        
        it 'sets effectively_reviewed_times to 1 if effectively_reviewed_times is 0' do
          @review_skill.effectively_reviewed_times = 0
          expect { @review_skill.update_effectively_reviewed_times( @reminded_times ) }.to change(@review_skill, :effectively_reviewed_times).to(1)          
        end
        
        it 'keeps effectively_reviewed_times unchange if effectively_reviewed_times is 1 or 2' do
          (1..2).each do |effectively_reviewed_times|
            @review_skill.effectively_reviewed_times = effectively_reviewed_times
            expect { @review_skill.update_effectively_reviewed_times( @reminded_times ) }.not_to change(@review_skill, :effectively_reviewed_times)
          end
        end
        
        it 'sets effectively_reviewed_times to 2 if effectively_reviewed_times is greater than 2' do
          (3..10).each do |effectively_reviewed_times|            
            @review_skill.effectively_reviewed_times = effectively_reviewed_times
            expect { @review_skill.update_effectively_reviewed_times( @reminded_times ) }.to change(@review_skill, :effectively_reviewed_times).to(2)            
          end
        end
        
      end
      
      context 'reminded_times is greater than 3' do
        it 'sets effectively_reviewed_times to 1' do
          (3..10).each do |reminded_times|            
            @review_skill.effectively_reviewed_times = 10            
            expect { @review_skill.update_effectively_reviewed_times( reminded_times ) }.to change(@review_skill, :effectively_reviewed_times).to(1)                       
          end
        end
      end
      
      context 'last_reviewed_date is today' do
        it 'keeps effectively_reviewed_times unchange' do
          @review_skill.last_reviewed_date = Date.today
          (0..10).each do |reminded_times| 
            expect { @review_skill.update_effectively_reviewed_times(reminded_times) }.not_to change(@review_skill, :effectively_reviewed_times)
          end
        end
      end
      
      it 'returns the change of effective review times' do
        @review_skill.effectively_reviewed_times = 5
        expect(@review_skill.update_effectively_reviewed_times(3)).to equal(-4)
      end
      
    end
    
    describe 'update_reminded_times' do
      
      it 'update reminded_times correctly' do
        (1...10).each do |reminded_times|          
          expect { @review_skill.update_reminded_times(reminded_times) }.to change(@review_skill, :reminded_times).by(reminded_times)
        end
      end
      
    end
    
    describe 'update_review_due_date' do
        
      it 'updates review_due_date for spelling skill according to effectively_reviewed_times' do
        
        [:spelling, :grammar, :translating, :speaking, :listening].each do |skill_symbol|
          
          spacing_factor = ReviewSkill::SPACING_FACTORS.fetch(skill_symbol)
          
          data = {
            1 => spacing_factor**(1+1),
            2 => spacing_factor**(2+1),
            3 => spacing_factor**(3+1),
            4 => spacing_factor**(4+1),
            5 => spacing_factor**(5+1),
          }
          
          data.each_pair do |effectively_reviewed_times, review_due_date_from_today|
            review_skill = ReviewSkill.new skill: ReviewSkill::SKILLS.fetch(skill_symbol) , effectively_reviewed_times: effectively_reviewed_times
            expect {review_skill.update_review_due_date}.to change(review_skill, :review_due_date).to(Date.today + review_due_date_from_today.days)         
          end
          
        end
        
      end         
      
    end
    
    describe 'increase_reviewed_times' do
      
      it 'increases reviewed_times by 1' do        
        expect { @review_skill.increase_reviewed_times }.to change(@review_skill, :reviewed_times).by(1)        
      end
      
    end
    
    describe 'update_last_reviewed_date' do
      
      it 'sets last_reviewed_date to current day' do                
        expect { @review_skill.update_last_reviewed_date }.to change(@review_skill, :last_reviewed_date).to(Date.today)                    
      end
          
    end
        
    describe 'process_review' do
      
      it 'calls the right methods' do
        allow(@review_skill).to receive(:update_effectively_reviewed_times).with(0)
        allow(@review_skill).to receive :update_review_due_date
        allow(@review_skill).to receive :increase_reviewed_times
        allow(@review_skill).to receive :update_last_reviewed_date
        allow(@review_skill).to receive(:update_reminded_times).with(0)
        @review_skill.process_review(0)
      end
      
      it "returns the change of score" do
        
        @review_skill.update_attribute :effectively_reviewed_times, 1
        expect(@review_skill.process_review(0)).to be 1
        
        @review_skill.update_attributes effectively_reviewed_times: 5, last_reviewed_date: Date.today - 2.days
        expect(@review_skill.process_review(3)).to equal(-4)
        
        @review_skill.update_attributes effectively_reviewed_times: 11, last_reviewed_date: Date.today - 2.days
        expect(@review_skill.process_review(0)).to equal(0)
        
        @review_skill.update_attributes effectively_reviewed_times: 10, last_reviewed_date: Date.today - 2.days
        expect(@review_skill.process_review(0)).to equal(0)
        
        @review_skill.update_attributes effectively_reviewed_times: 11, last_reviewed_date: Date.today - 2.days
        expect(@review_skill.process_review(3)).to equal(-9)
        
      end
      
    end       
    
  end
  
end
