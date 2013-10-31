#'use strict'
#
#$ = jQuery
#
#$ ->
#  $('#create_user').click (event)->
#    event.preventDefault()
#    $.ajax
#      type: 'post'
#      dataType: 'json'
#      async: false
#      url: users_path
#      data: $('#new_user').serialize()
#      success: (response) ->
#        if response.status is 'ok'
#          window.location.href = response.redirect_to
#        else if response.status is 'error'                    
#          $('#create_user_error').html("<span id=#{response.error.on_attribute}_#{response.error.type}_error class='error_message' >#{response.error.message}</span>")