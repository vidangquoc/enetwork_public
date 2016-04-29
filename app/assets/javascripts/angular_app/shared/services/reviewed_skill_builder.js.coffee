'use strict'

app.factory 'reviewedSkillBuilder', ->
  
  class ReviewedSkillBuilder
  
    build: (points, for_mode) ->
      
      reviewed_skills_for_mode = {
        reviewing: ['spelling', 'listening']
        reviewing_early: ['spelling', 'listening'],
        learning: ['spelling', 'grammar', 'listening'],
      }
      
      reviewed_skills = reviewed_skills_for_mode[for_mode]
      
      points_with_reviewed_skill = []
      
      for reviewed_skill in reviewed_skills
        
        for point in points
          
          breake if(!point.main_example?.sound?.has_data? && reviewed_skill == 'listening')
          
          cloned_point = @clone_point(point)
          
          cloned_point.reviewed_skill = reviewed_skill
          
          points_with_reviewed_skill.push(cloned_point)
          
      points_with_reviewed_skill    
    
    clone_point: (point) -> JSON.parse(JSON.stringify(point))      
        
  
  new ReviewedSkillBuilder()