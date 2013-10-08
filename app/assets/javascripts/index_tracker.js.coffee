class IndexTracker
  
  turn: 1  
  sub_index: 0
  reminded_words: {}
  reminded_times: {}
  reminded_tracker: {}
  excluded_indexes: {}
  points:[]
  
  constructor: (@points) ->  
  
  next: ->
         
    @sub_index += 1
    
    if @turn == 1          
    
      if @sub_index == @points.length
      
        if @turn of @reminded_words
          @turn += 1 
          
        @sub_index = 0
        @reminded_tracker = {}
            
    else
    
      if @sub_index == @reminded_words[(@turn - 1).toString()].length
      
        if @turn of @reminded_words
          @turn += 1      
        else       
          @turn = 1;
          @reminded_words = {}
          
        @sub_index = 0;
        @reminded_tracker = {}
    
    if !this.is_all_indexes_excluded()
      while ( this.is_index_excluded( this.current() ) )
        this.next();
                
    this.current();
  
  
  previous: ->
  
    current_sub_index = @sub_index
    found = false
    
    while @sub_index > 0
    
      @sub_index -= 1
      
      if ! this.is_index_excluded this.current()
        found = true;
        break;
          
    @sub_index = current_sub_index if !found
    
    this.current();
    
        
  current: ->
  
    index = 0
    
    if @turn == 1
    
        index = @sub_index;
        
    else
    
      if (@turn - 1) of @reminded_words
      
        index = @reminded_words[@turn - 1][@sub_index]
    
    index;
    
  
  is_index_excluded: (index) ->  
    @excluded_indexes[index] or false   
  
  
  is_all_indexes_excluded: ->
    @excluded_indexes.length == @points.length
  
  
  get_reminded_times: ->
  
    for point in @points
      @reminded_times[point.id] = 0 if point.id not of @reminded_times
      
    @reminded_times
        
            
  record_reminding: ->
    
    word_index = this.current()
               
    if @turn not of @reminded_words
      @reminded_words[@turn] = []
    
    if word_index not in @reminded_words[@turn.toString()]
    
      @reminded_words[@turn.toString()].push word_index
    
    word = @points[word_index]
    if word.id not in @reminded_tracker
    
      if word.id not of @reminded_times        
        @reminded_times[word.id] = 1
      else      
        @reminded_times[word.id] += 1
      
      @reminded_tracker[word.id] = true
  
  
  get_active_words: ->     
        
    if @turn > 1
    
      @points[index].id for index in @reminded_words[@turn - 1]
    
    else
       
      point.id for point in @points