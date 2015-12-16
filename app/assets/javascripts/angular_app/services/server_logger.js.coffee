app.factory 'serverLogger', ['$http', '$location', 'deviceDetector', ($http, $location, deviceDetector) ->
  
  class ServerLogger
  
    log: (content) ->
      
      device_info = "Device: " + deviceDetector.device
      device_info += " | OS: " + deviceDetector.os
      device_info += " | OS Version: " + deviceDetector.os_version
      device_info += " | Browser: " + deviceDetector.browser
      device_info += " | Browser Version: " + deviceDetector.browser_version
      
      $http.post("logs", content: content, type: 'Javascript', device: device_info)
     
    log_error: (message) ->  
      
      content = "Message: " + message
      content += ", URL: " + $location.url()
      
      @log(content)
      
  new ServerLogger()
  
]