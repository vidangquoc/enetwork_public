#= require cropper/cropper
$=jQuery

#public functions
window.initializeBeloved = ->
  
  setupCropBox(image_of_beloved_url) if setup_image_cropping_on_start? && setup_image_cropping_on_start
  
  $('.error_tip').tooltip
    title: -> $(this).attr('title')
    trigger: 'manual'
  .on 'change', -> hide_errors()
  
  $('#image_of_beloved_change_btn').on 'click', ->
    
    $('#beloved_compliment_and_image, #image_cropping_canvas').toggle()
    
    $('#user_image_of_beloved').val('')
    
  #$('#image_of_beloved_cancel_btn').on 'click', ->
  #  
  #  destroy_existing_cropper()
  #  
  #  $('#beloved_compliment_and_image, #image_cropping_canvas').toggle()
  
  $('#user_image_of_beloved').on 'click', -> $(this).val('')
  
  $('#user_image_of_beloved').on 'change', ->
    
    if supportDataUri()
      
      files = $('#user_image_of_beloved').prop('files');
    
      setupCropBox(URL.createObjectURL(files[0])) if (files.length > 0)  #load file to cropper without uploading the image            
      
    else
      
      uploadImage() #upload image first
  
  $('#image_of_beloved_crop_btn').on 'click',  cropImage
  
  $('#image_of_beloved_zoom_in_btn')
  .on 'click', zoom_in
  .on 'mousedown', (event) -> start_zoom_in() if event.which == 1      
  .on 'mouseup', (event)-> stop_zoom() if event.which == 1
      
  $('#image_of_beloved_zoom_out_btn')
  .on 'click', zoom_out
  .on 'mousedown', (event) -> start_zoom_out() if event.which == 1
  .on 'mouseup', (event)-> stop_zoom() if event.which == 1

window.getCompliment = (options)->
  
  options = options || {}
  
  $('#image_of_beloved_canvas').hide()
  
  $.ajax
    url: '/compliments/one'
    data: {for_task: options.for_task, for_correctness_percentage: options.for_correctness_percentage}
    success: (response)->
      
      compliment = if response? then response.content else ''
            
      $('#image_of_beloved_canvas').show()
      
      $('#beloved_compliment').html(compliment).show()
      
      options.callback() if options.callback?
            
      
window.setCompliment = (compliment)->
  
  $('#beloved_compliment').html(compliment).show()
  
  
#private functions
start_zoom_out  = -> $('#image_of_beloved_zoom_control_buttons').data 'zoom_interval', setInterval(zoom_out, 100)
start_zoom_in   = -> $('#image_of_beloved_zoom_control_buttons').data 'zoom_interval', setInterval(zoom_in, 100)
stop_zoom       = -> clearInterval $('#image_of_beloved_zoom_control_buttons').data('zoom_interval')
zoom_out        = -> $('#image_of_beloved').cropper('zoom', - 0.01)
zoom_in         = -> $('#image_of_beloved').cropper('zoom', 0.01)
        
uploadImage = ->
  
  show_loader()
  
  $.ajax
  
    method: 'put'
    url: '/upload_image_of_beloved'
    data: new FormData($('#image_cropping_form').get(0))
    contentType: false
    processData: false
  .done (response)-> setupCropBox(response.image_url)         
  .always -> hide_loader(); show_cut_button()
      
cropImage = ->
  
  form_data =  new FormData($('#image_cropping_form').get(0))
  
  if $('#image_of_beloved').data('cropping_enabled')? and $('#image_of_beloved').data('cropping_enabled')
    croppingData = $('#image_of_beloved').cropper('getData')
    form_data.append('user[image_of_beloved_cropping_data][width]', croppingData.width)
    form_data.append('user[image_of_beloved_cropping_data][height]', croppingData.height)
    form_data.append('user[image_of_beloved_cropping_data][x]', croppingData.x)
    form_data.append('user[image_of_beloved_cropping_data][y]', croppingData.y)
  
  url = if supportDataUri() then '/upload_and_crop_image_of_beloved' else '/crop_image_of_beloved'
  
  show_loader();
  hide_zoom_control_buttons();
  hide_cut_button();
  
  $.ajax
  
    method: 'put'
    url: url
    data: form_data
    contentType: false
    processData: false
    
  .done (response)->
      
      shrink_cropping_container();
      destroy_existing_cropper();
      
      $('#beloved_compliment_and_image, #image_cropping_canvas').toggle()
      
      $('#image_of_beloved').attr('src', response.image_url + '?' + Math.random())
      
      $('#current_image_of_beloved').attr('src', response.image_url + '?' + Math.random())
      
      $('#beloved_compliment').hide()
      
  .fail (response)->
        
    show_errors(response.responseJSON) if response.status == 422 # unprocessable entity
    
  .always ->
    hide_loader()
    show_cut_button()
      
  
show_errors = (errorJSON)->    
  
  for key, errors of errorJSON
        
    $field = $('#user_' + key)
    
    $field.closest('.form-group').addClass('has-error')
    
    $field.attr('title', errors[0])
    
    $field.tooltip('show')

hide_errors = ->
  $('.form-group').removeClass('has-error')
  $('.error_tip').tooltip('hide')

setupCropBox = (image_url)->
  
  destroy_existing_cropper();
  
  replace_image(image_url);
   
  enlarge_cropping_container();
  
  show_cut_button();
  
  show_zoom_control_buttons()
    
  $('#image_of_beloved').cropper
  
    resizable: false
    dragCrop: false
    responsive: false
    rotatable: false
    autoCrop: true
    movable: false
    strict: false
    autoCropArea: 1
    aspectRatio: 1/1
    preview: '#image_of_beloved_preview'    
    built: ->
      
      $('#image_of_beloved').cropper('setCropBoxData', {left: 35, top: 35, width: 200, height: 200})
      
      imageData = $('#image_of_beloved').cropper('getImageData')
                     
      zoom = 270/(if imageData.aspectRatio < 1 then imageData.naturalWidth else imageData.naturalHeight)             
                        
      $('#image_of_beloved').cropper('setZoom', zoom)
      
    dragmove: (event) ->
                      
      constraintCanvasBorder()
      
    dragend:->
      
      constraintCanvasBorder()
      
    zoomout: ->
                      
      setCanvasBorderContraintTimeout()

    $('#image_of_beloved').data('cropping_enabled', true)
      
setCanvasBorderContraintTimeout = ->
  
  $image = $('#image_of_beloved')
                
  clearTimeout( $image.data('constraintCanvasBorderTimeout') ) if $image.data('constraintCanvasBorderTimeout')?
  
  $image.data('constraintCanvasBorderTimeout', setTimeout(constraintCanvasBorder, 200) )
  
  
constraintCanvasBorder =->
  
  $image = $('#image_of_beloved')
  
  dropBoxData = $image.cropper('getCropBoxData')
  canvaData   = $image.cropper('getCanvasData')   
  
  $image.cropper('setCanvasData', top: dropBoxData.top) if canvaData.top > dropBoxData.top
  $image.cropper('setCanvasData', left: dropBoxData.left) if canvaData.left > dropBoxData.left 

supportDataUri = -> $('<input type="file">').prop('files')? && (window.URL? && URL.createObjectURL?)

show_loader = -> $('#image_of_beloved_loader_container').show()

hide_loader = -> $('#image_of_beloved_loader_container').hide()

hide_zoom_control_buttons = -> $('#image_of_beloved_zoom_control_buttons').hide()

show_zoom_control_buttons = -> $('#image_of_beloved_zoom_control_buttons').show()

hide_cut_button = -> $('#image_of_beloved_crop_btn').hide()
                                           
show_cut_button = -> $('#image_of_beloved_crop_btn').show()

enlarge_cropping_container = -> $('#image_of_beloved_cropping_container').css width: 270, height: 270

shrink_cropping_container = -> $('#image_of_beloved_cropping_container').css width: 200, height: 200

replace_image = (image_url)->
  
  $('#image_of_beloved_cropping_container img').remove()
          
  image_url = image_url + ( if supportDataUri() then ''  else '?' + Math.random() )
  
  $image = $('<img>').attr('id', 'image_of_beloved').attr('src', image_url)
  
  $('#image_of_beloved_cropping_container').append($image)
  
destroy_existing_cropper = ->
  hide_zoom_control_buttons()
  shrink_cropping_container()
  $('#image_of_beloved').cropper('destroy')
  $('#image_of_beloved').data('cropping_enabled', false)
  $('#image_of_beloved').attr('src', $('#current_image_of_beloved').attr('src') )