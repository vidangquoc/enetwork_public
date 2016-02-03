app.factory 'Uploader', ['Upload', 'Constants', (Upload, Constants) ->
  
  class Uploader
  
    upload: (config)->
      
      config.url = Constants.api_endpoint + config.url
      
      @_strip_null_values(config.data)
      
      Upload.upload(config)
      
    _strip_null_values: (object)->
      for key, value of object
        if value == null
          delete object[key]
        else if typeof(value) == "object"
          @_strip_null_values(value)
        
      
  new Uploader()

]