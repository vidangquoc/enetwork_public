class AppLog < ActiveRecord::Base
end

class << AppLog
  
  def log(content, type = nil, device = nil)
    
    type = type || 'Unknown'
    device = device || 'Unknown'
    
    create(
      log_type: type,
      content: content,
      device: device
    )
    
  end
  
end
