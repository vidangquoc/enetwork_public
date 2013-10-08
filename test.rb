#class A
#    
#  if not method_defined? :method_missing_original
#    puts "about to define"
#    alias_method :method_missing_original, :method_missing
#  else
#    puts "has defined"
#  end
#  
#  def method_missing(method_name, *args, &block)
#    puts "method missing"
#  end
#  
#  if method_defined? :method_missing_original
#    puts "b is defined"
#  else
#    puts "b is not defined"
#  end
#  
#end

class Array
  
  if !method_defined?(:method_missing_original)
    Lg.log('about to define')
    alias_method :method_missing_original, :method_missing #if not method_defined? :method_missing_original
  else
    Lg.log('has defined')
  end
    
  def method_missing(method_name, *args, &block)    
    matches = method_name.to_s.match(/^has_(\d+)_(\w+)$/)    
    if matches      
      define_has_n_associates(method_name)
      self.send(method_name,args[0]) #execute the method and return the result
    else           
      method_missing_original(method_name, *args, &block)
    end
  end
  
end  