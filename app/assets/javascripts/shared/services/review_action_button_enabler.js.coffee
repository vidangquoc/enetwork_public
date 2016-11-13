'use strict'

app.factory 'reviewActionButtonEnabler', ->
  
  class ReviewActionButtonEnabler
  
    is_enable: (button_name, stage, skill, is_reminding, is_private_point, is_mastered) ->
      
      #stage = $scope.states.current_stage
      #skill = $scope.current_point.reviewed_skill
      #is_reminding = $scope.states.show_reminding
      #is_private_point = $scope.current_point.is_private
      #is_mastered = $scope.states.mastered_skills[$scope.current_point.id + ":" + $scope.current_point.reviewed_skill]?
      
      shown_buttons = []
      
      if stage == 'asking'
        
        if skill == 'interpret'
          shown_buttons.push('play_sound')
          shown_buttons.push('edit') if is_private_point && is_reminding
          shown_buttons.push('view_image') if is_reminding
        else if skill == 'pronounce'
          shown_buttons.push('edit') if is_private_point && is_reminding
          shown_buttons.push('view_image') if is_reminding
        else if skill == 'grammar'
          shown_buttons.push('view_lesson') if ! is_private_point
        else if skill == 'sentence_dictate'
          shown_buttons.push('speech')
          shown_buttons.push('edit') if is_private_point
          shown_buttons.push('view_lesson') if ! is_private_point
          shown_buttons.push('master') if ! is_mastered      
        else if skill == 'sentence_reverse_interpret'
          shown_buttons.push('speech')
          shown_buttons.push('edit') if is_private_point && is_reminding
          shown_buttons.push('view_lesson') if ! is_private_point
        else if skill == 'sentence_listen_and_repeat'
          shown_buttons = ['play_sound', 'speech']
          shown_buttons.push('edit') if is_private_point && is_reminding
          shown_buttons.push('view_lesson') if ! is_private_point
          
      else
        
        if skill == 'interpret'
          shown_buttons.push('play_sound')
          shown_buttons.push('view_image')
          shown_buttons.push('edit') if is_private_point
          shown_buttons.push('master') if ! is_mastered
          shown_buttons.push('umaster') if is_mastered
        else if skill == 'pronounce'
          shown_buttons.push('play_sound')        
          shown_buttons.push('view_image')
          shown_buttons.push('edit') if is_private_point
          shown_buttons.push('master') if ! is_mastered
          shown_buttons.push('umaster') if is_mastered
        else if skill == 'grammar'
          shown_buttons.push('view_lesson') if ! is_private_point
          shown_buttons.push('master') if ! is_mastered
          shown_buttons.push('umaster') if is_mastered
        else if skill == 'sentence_dictate'
          #shown_buttons.push('edit') if is_private_point
          #shown_buttons.push('view_lesson') if ! is_private_point
          #shown_buttons.push('master') if ! is_mastered
          #shown_buttons.push('umaster') if is_mastered
        else if skill == 'sentence_reverse_interpret'
          shown_buttons.push('edit') if is_private_point
          shown_buttons.push('view_lesson') if ! is_private_point
          shown_buttons.push('master') if ! is_mastered
          shown_buttons.push('umaster') if is_mastered
        else if skill == 'sentence_listen_and_repeat'
          shown_buttons.push('edit') if is_private_point
          shown_buttons.push('view_lesson') if ! is_private_point
          shown_buttons.push('master') if ! is_mastered
          shown_buttons.push('umaster') if is_mastered
      
      (shown_buttons.indexOf(button_name) != -1)
      
  new ReviewActionButtonEnabler()