app.factory 'serverLogger', ['$http', '$location', ($http, $location) ->
  
  class ServerLogger
  
    log: (content) ->
      
      $http.post("logs", content: content, type: 'Javascript')
     
    log_error: (message) ->  
      
      content = "Message: " + message
      content += ", URL: " + $location.url()
      
      @log(content)
      
  new ServerLogger()
  
]