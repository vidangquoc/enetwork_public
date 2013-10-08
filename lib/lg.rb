module Lg
  class Lg < Logger
    def format_message(severity,ts,progname,msg)
      "#{ts.to_formatted_s(:db)} #{msg}\n"
    end
  
    def log(msg)
      self.info(msg)
    end
  end

  def self.create_logfile(name)
    filename = name + '.log'
    file = File.open(File.join(Rails.root, 'log', filename), File::WRONLY|File::CREAT|File::APPEND)
    file.sync = true
    Lg.new(file)
  end
  
  def self.create_log(name)
    define_method name do      
      instance_variable_get("@#{name}") || instance_variable_set("@#{name}", create_logfile(name.to_s))
    end
    module_function name    
  end
     
  create_log :debug
  
  create_log :manual_check
  
  def self.log(msg)
    self.debug.log(msg)
  end   
  
end

