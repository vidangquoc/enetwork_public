module Cache
  
  class Cleaner
    
    def self.clear_index
      cache_file = Rails.root.join('public','index.html')
      File.delete(cache_file) if File.exist? cache_file
    end
    
  end
  
end