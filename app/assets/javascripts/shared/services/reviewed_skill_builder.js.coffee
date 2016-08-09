'use strict'

app.factory 'reviewedSkillBuilder', ->
  
  class ReviewedSkillBuilder
  
    build: (points) ->
      
      points_with_reviewed_skill = []
      
      for point in points
                
        if point.reviewed_skill? && point.reviewed_skill #reviewed
          
          points_with_reviewed_skill.push(point)
          
          if point.reviewed_skill == 'spelling' && (point.is_private? && point.is_private) && point.main_example?
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'dictating')
        
        else #new
          
          points_with_reviewed_skill.push @clone_point_for_skill(point, 'spelling')
          
          points_with_reviewed_skill.push @clone_point_for_skill(point, 'pronouncing')
          
          if point.is_valid
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'grammar') if point.question?
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'translating') if point.main_example?
          
          
      points_groupped_by_skill = []
      
      for reviewed_skill in ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening']    
        
        for point in points_with_reviewed_skill
          
          points_groupped_by_skill.push(point) if point.reviewed_skill == reviewed_skill
            
      points_groupped_by_skill
    

    build_for_lesson_preview: (points, skills_to_build) ->
      
      if skills_to_build == 'all'
        
        skills_to_build = ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening']
      
      else
         
        skills_to_build =  ( skill.replace(/^ +/).replace(/ $/) for skill in skills_to_build.split(',') )
      
      points_with_reviewed_skill = []
      
      for point in points                            
        
        for skill in skills_to_build
          
          if skill == 'spelling'
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'spelling')
            
          if skill == 'pronouncing'
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'pronouncing')
          
          if skill == 'dictating'
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'dictating')
            
          if skill == 'grammar' && point.question?
        
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'grammar')
            
          if skill == 'translating' && point.main_example?
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'translating')
          
          if skill == 'speaking' && point.main_example?
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'speaking')
            
          if skill == 'listening' && point.main_example?
            
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'listening')
          
      points_groupped_by_skill = []
      
      for reviewed_skill in ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening']    
        
        for point in points_with_reviewed_skill
          
          points_groupped_by_skill.push(point) if point.reviewed_skill == reviewed_skill
      
      points_groupped_by_skill    
    

    clone_point_for_skill: (point, skill) ->
      
      point = JSON.parse(JSON.stringify(point))
      
      point.reviewed_skill = skill
      
      point
        
  new ReviewedSkillBuilder()