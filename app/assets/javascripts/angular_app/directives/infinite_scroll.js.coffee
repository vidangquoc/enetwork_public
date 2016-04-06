### ng-infinite-scroll - v1.0.0 - 2013-02-23 ###
mod = angular.module('infinite-scroll', [])
mod.directive 'infiniteScroll', [
  '$rootScope'
  '$window'
  '$timeout'
  ($rootScope, $window, $timeout) ->
    { link: (scope, elem, attrs) ->
      console.log 'LINKED'
      checkWhenEnabled = undefined
      handler = undefined
      scrollDistance = undefined
      scrollEnabled = undefined
      $window = angular.element($window)
      scrollDistance = 0
      if attrs.infiniteScrollDistance != null
        scope.$watch attrs.infiniteScrollDistance, (value) ->
          scrollDistance = parseInt(value, 10)
      scrollEnabled = true
      checkWhenEnabled = false
      if attrs.infiniteScrollDisabled != null
        scope.$watch attrs.infiniteScrollDisabled, (value) ->
          scrollEnabled = !value
          if scrollEnabled and checkWhenEnabled
            checkWhenEnabled = false
            return handler()
          return

      handler = ->
        elementBottom = undefined
        remaining = undefined
        shouldScroll = undefined
        windowBottom = undefined
        windowBottom = $window.height() + $window.scrollTop()
        elementBottom = elem.offset().top + elem.height()
        remaining = elementBottom - windowBottom
        shouldScroll = remaining <= $window.height() * scrollDistance
        if shouldScroll and scrollEnabled
          if $rootScope.$$phase
            return scope.$eval(attrs.infiniteScroll)
          else
            return scope.$apply(attrs.infiniteScroll)
        else if shouldScroll
          return checkWhenEnabled = true
        return

      $window.on 'scroll', handler
      scope.$on '$destroy', ->
        $window.off 'scroll', handler
      $timeout (->
        if attrs.infiniteScrollImmediateCheck
          if scope.$eval(attrs.infiniteScrollImmediateCheck)
            return handler()
        else
          return handler()
        return
      ), 0
 }
]
