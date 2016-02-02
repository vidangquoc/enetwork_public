app.factory "httpApi", ['$http', 'Constants', ($http, Constants)->
  
  httpApi = (options)->
    
    options.url = api_url(options.url)
    
    $http(options)
  
  httpApi.get = (url, data, options) -> $http.get(api_url(url), data, options)
  
  httpApi.post = (url, data, options) -> $http.post(api_url(url), data, options)
  
  httpApi.put = (url, data, options) -> $http.put(api_url(url), data, options)
  
  httpApi.delete = (url, data, options) -> $http.delete(api_url(url), data, options)
    
  remove_slashes_at_the_beginning = (url)-> url.replace(/^(\s)*(\/)*/, '')
    
  api_endpoint = Constants.api_endpoint
  
  api_url = (url) -> api_endpoint + remove_slashes_at_the_beginning(url)
    
  return httpApi
    
]