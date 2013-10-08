class String
  
  def parse_date
    
    begin
      
      Date.send(self)
      
    rescue NoMethodError
      
      #begin
      #  
      #  to_date
      #  
      #rescue Exception
        
        patern_method_map = {
          /^none$/ => 'parse_none',
          /^(\d+) (\w+) from (now|today)$/ => 'parse_number_of_units_from_now',
          /^(\d+) (\w+) ago$/ => 'parse_number_of_units_ago',
          /^the day after tomorrow$/ => 'parse_the_day_after_tomorrow'
        }
        
        patern_method_map.each do |patern, method|
          matches = gsub(/\s+/, ' ').strip.match patern        
          return send(method, matches) if matches
        end               
             
        #raise InvalidDateString, "The string '#{self}' can't be parsed to date"
        to_date
        
      #end           
      
    end
    
  end
  
  private
  
  def parse_number_of_units_from_now(matches)      
    number = matches[1].to_i
    unit = matches[2]
    number.send(unit).from_now.to_date
  end
  
  def parse_number_of_units_ago(matches)
    number = matches[1].to_i
    unit = matches[2]
    number.send(unit).ago.to_date
  end  
  
  def parse_the_day_after_tomorrow(matches)
    Date.today + 2.days
  end
  
  def parse_none(matches)
    nil
  end
  
end

class InvalidDateString < Exception
end