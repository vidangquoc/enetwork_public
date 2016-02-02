app.factory 'Uploader', ['Upload', 'Constants', (Upload, Constants) ->
  
  class Uploader
  
    upload: (options)->
      
      options.url = Constants.api_endpoint + options.url
      
      Upload.upload(options)
      
  new Uploader()

]