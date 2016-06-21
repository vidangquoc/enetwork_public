'use strict'

app.factory 'reviewedSkillBuilder', ->
  
  class ReviewedSkillBuilder
  
    build: (points) ->
      
      points_with_reviewed_skill = []
      
      for point in points
                
        if point.reviewed_skill? && point.reviewed_skill
          
          points_with_reviewed_skill.push(point)
        
        else
          
          points_with_reviewed_skill.push @clone_point_for_skill(point, 'spelling')
          
          points_with_reviewed_skill.push @clone_point_for_skill(point, 'pronouncing')
          
          if point.question?
          
            points_with_reviewed_skill.push @clone_point_for_skill(point, 'grammar')
          
          
      points_groupped_by_skill = []
      
      for reviewed_skill in ['spelling', 'pronouncing', 'grammar', 'translating', 'speaking', 'listening']    
        
        for point in points_with_reviewed_skill
          
          points_groupped_by_skill.push(point) if point.reviewed_skill == reviewed_skill
      
      points_groupped_by_skill  
          
    
    clone_point_for_skill: (point, skill) ->
      
      point = JSON.parse(JSON.stringify(point))
      
      point.reviewed_skill = skill
      
      point
        
  new ReviewedSkillBuilder()