app.factory 'serverLogger', ['$injector', ($injector) ->
  
  httpApi         = $injector.get('httpApi')
  deviceDetector  = $injector.get('deviceDetector')
  $location       = $injector.get('$location')
  
  class ServerLogger
  
    log: (content) ->
      
      device_info = "Device: " + deviceDetector.device
      device_info += " | OS: " + deviceDetector.os
      device_info += " | OS Version: " + deviceDetector.os_version
      device_info += " | Browser: " + deviceDetector.browser
      device_info += " | Browser Version: " + deviceDetector.browser_version
      
      httpApi.post("logs", content: content, type: 'Javascript', device: device_info)
      
      console?.log(content)
     
    log_error: (message) ->  
      
      content = "Message: " + message
      content += ", URL: " + $location.url()
      
      @log(content)
      
  new ServerLogger()
  
]