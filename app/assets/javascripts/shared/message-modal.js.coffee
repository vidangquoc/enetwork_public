'use strict'

$ = jQuery
    
$ ->

  $("#enetworkModal").modal({show: false})
  
class @Enetwork extends Enetwork
  @showMessage: (message)->
    $("#enetworkModalBody").html(message)
    $("#enetworkModal").modal('show')