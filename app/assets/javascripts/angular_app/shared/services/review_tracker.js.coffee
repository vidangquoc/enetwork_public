'use strict'

app.factory 'reviewTracker', ->
  
  class ReviewTracker
  
    constructor: ->
      
      @reset({points: []})
    
    reset: (data,end_turn)->
      
      @points = data.points
                
      @turn = data.turn || 1
    
      @big_turn = data.big_turn || 1
      
      @reminded_points = data.reminded_points || {}
      
      @point_id = data.point_id || (if @points[0]? then @points[0].id else null)
      
      @end_turn = end_turn || null
      
    data: ->
      
      point_ids = (point.id for point in @points)
      
      {point_ids: point_ids, turn: @turn, big_turn: @big_turn, reminded_points: @reminded_points, point_id: @point_id}
          
    current_point: -> (point for point in @points when point.id is @point_id)[0]
      
    next_point: ->
      
      previous_point = @current_point()
      
      previous_big_turn = @big_turn
      
      @_next();
      
      @_next() if @current_point().id == previous_point.id && @big_turn == previous_big_turn #skip to next point if the current point is the previous point in the same big turn
      
      @current_point()
    
    previous_point: -> @_previous(); @current_point()
    
    current_index: -> @_current_index()
      
    
    record_reminding: ->
      
      point_id = @_current()
                     
      @reminded_points[@turn.toString()] = [] if @turn.toString() not of @reminded_points    
          
      @reminded_points[@turn.toString()].push(point_id) if point_id not in @reminded_points[@turn.toString()]
    
    
    active_ids: ->
    
      active_ids =  @reminded_points[(@turn - 1).toString()] 
            
      active_ids = (point.id for point in @points) if not active_ids?
            
      active_ids       
    
    
    reminded_times: ->
      
      reminded_times = {}       
      
      for turn, point_ids of @reminded_points
      
        for id in point_ids
        
          if ( id of reminded_times ) then reminded_times[id.toString()] += 1 else reminded_times[id] = 1          
      
      for point in @points
      
        reminded_times[point.id] = 0 if point.id not of reminded_times
        
      reminded_times
    
    
    point_count: -> @points.length
    
     
    _next: ->
                             
      index = @_current_index() + 1
      
      while true
                                    
        for i in [index...@points.length]
        
          ( index = i; break ) if @points[i].id in @active_ids()
                  
        if  index < @points.length && @points[index].id in @active_ids()
        
          break
          
        else
          
          (@end_turn @big_turn if @end_turn?; @big_turn += 1) if !@reminded_points[@turn.toString()]? || @reminded_points[@turn.toString()].length == 0
        
          @turn += 1; index = 0;
      
      @point_id = @points[index].id       
      
      @_current()               
    
          
    _previous: ->
    
      index = current_index = @_current_index()       
      
      while index > 0         
        
        index -= 1
        
        break if @points[index].id in @active_ids()
                                  
      index = current_index if @points[index].id not in @active_ids()
                
      @point_id = @points[index].id
      
      @_current();
      
          
    _current: -> @point_id
    
    
    _current_index: -> (index for point, index in @points when point.id is @point_id)[0]
  
  new ReviewTracker()