#= require taken_tests/test

'use strict'

$=jQuery

$ ->
  
  $('#ready_for_test_lnk').click (event)->
    
    event.preventDefault()
    
    $.ajax
      method: 'post'
      success: (response) ->
        
        $('#main_container .row').html(response)
        
        $('#main_container .row').find("script").each (i) -> eval $(this).text()
        
        initialize_test()
                