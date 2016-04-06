// Ionic Starter App

// angular.module is a global place for creating, registering and retrieving Angular modules
// 'starter' is the name of this angular module example (also set in a <body> attribute in index.html)
// the 2nd parameter is an array of 'requires'
// 'starter.services' is found in services.js
// 'starter.controllers' is found in controllers.js
var app = angular.module('starter',
                         ['ionic','ionic.service.core',
                          'angular-flash.service',
                          'angular-flash.flash-alert-directive',
                          'Devise',
                          'ng.deviceDetector',
                          'ngFileUpload',
                          'ngCordova',
                          'LocalStorageModule',
                          'diff-match-patch'
                        ])

app.run(function($ionicPlatform) {
  $ionicPlatform.ready(function() {
    // Hide the accessory bar by default (remove this to show the accessory bar above the keyboard
    // for form inputs)
    if (window.cordova && window.cordova.plugins && window.cordova.plugins.Keyboard) {
      cordova.plugins.Keyboard.hideKeyboardAccessoryBar(true);
      cordova.plugins.Keyboard.disableScroll(true);

    }
    if (window.StatusBar) {
      // org.apache.cordova.statusbar required
      StatusBar.styleDefault();
    }
    
    if (navigator.splashscreen) {
      navigator.splashscreen.hide();
    }
    
    //if (window.plugins && window.plugins.nativepagetransitions) {
    //  // override any default you want
    //  window.plugins.nativepagetransitions.globalOptions.duration = 500;
    //  window.plugins.nativepagetransitions.globalOptions.iosdelay = 350;
    //  window.plugins.nativepagetransitions.globalOptions.androiddelay = 350;
    //  window.plugins.nativepagetransitions.globalOptions.winphonedelay = 350;
    //  window.plugins.nativepagetransitions.globalOptions.slowdownfactor = 4;
    //  // these are used for slide left/right only currently
    //  window.plugins.nativepagetransitions.globalOptions.fixedPixelsTop = 0;
    //  window.plugins.nativepagetransitions.globalOptions.fixedPixelsBottom = 0;
    //}
    
  });
})
