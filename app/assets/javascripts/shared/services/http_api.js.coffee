app.factory "httpApi", ['$http', 'Constants', ($http, Constants)->
  
  httpApi = (config)->
    
    config.url = api_url(config.url)
    
    $http(config)
  
  httpApi.get = (url, config) -> $http.get(api_url(url), config)
  
  httpApi.post = (url, data, config) -> $http.post(api_url(url), data, config)
  
  httpApi.put = (url, data, config) -> $http.put(api_url(url), data, config)
  
  httpApi.delete = (url, config) -> $http.delete(api_url(url), config)
    
  remove_slashes_at_the_beginning = (url)-> url.replace(/^(\s)*(\/)*/, '')
    
  api_url = (url) -> Constants.api_endpoint + remove_slashes_at_the_beginning(url)
    
  return httpApi
    
]