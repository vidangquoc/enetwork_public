#= require jquery
#= require jquery-ui/effect-shake
#= require enetwork
#= require angular_custom
#= require angular-devise
#= require angular-resource
#= require ng-file-upload-shim
#= require ng-file-upload
#= require angular-css
#= require angular-route/angular-route
#= require modules/angular-flash-custom
#= require one_page_app/main.js

window.app = angular.module('app',[
  'ngRoute',
  'angular-flash.service',
  'angular-flash.flash-alert-directive',
  'ngResource',
  'Devise',
  'ngFileUpload',
  'door3.css'
])

app.config([ '$routeProvider', ($routeProvider)->
        
    $routeProvider
      .when('/',
        templateUrl: "test"
        controller: 'TestController'
      ).when('one_page/angular',
        templateUrl: "test"
        controller: 'TestController'
      )
])

app.directive('test', ->
  restrict: 'A'
  scope:
    kick: '&'
  link: (scope, element, attrs) ->
    console.log 'linked'
    scope.kick()
)

app.controller('TestController', ($scope)->
  $scope.say = ->
    alert('What?')
)