app.factory 'reviewDataStorer', ['$injector', ($injector) ->
  
  $filter = $injector.get('$filter')
  localStorageService   = $injector.get('localStorageService')
  
  serverLogger.log("Local Storage is not supported") if ! localStorageService.isSupported
  
  class ReviewDataStorer
  
    store: (states, data) ->
      
      if @local_storage_supported()
        
        localStorageService.set('review', {valid_date: @format_date(new Date()), states: states, review_data: data})
        
    restore: ->  
    
      if @local_storage_supported()
        
        localStorageService.get('review')
        
    review_data_available: ->
      
      if @local_storage_supported()
        
        stored_data = localStorageService.get('review')
        
        stored_data?.valid_date? && stored_data.valid_date == @format_date( new Date() ) && stored_data.review_data.point_ids?.length > 0
      
      else
        
        false
        
    local_storage_supported: -> localStorageService.isSupported
    
    format_date: (date)-> $filter('date')(date, 'MM/dd/yyyy')
    
  new ReviewDataStorer()
  
]  