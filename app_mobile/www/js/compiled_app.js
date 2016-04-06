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

app.constant("Constants", {
  domain: 'encake.com',
  android_sender_id: '613595444997',
  api_endpoint: 'http://192.168.0.107:3000/',
  asset_host: 'http://192.168.0.107:3000/',
  run_on_test_device: true
});

app.config([
  "$httpProvider", function($httpProvider) {
    return $httpProvider.defaults.withCredentials = true;
  }
]);

app.config([
  "$ionicConfigProvider", function($ionicConfigProvider) {
    $ionicConfigProvider.views.maxCache(50);
    $ionicConfigProvider.scrolling.jsScrolling(false);
    return $ionicConfigProvider.views.transition('none');
  }
]);

app.config([
  'localStorageServiceProvider', function(localStorageServiceProvider) {
    return localStorageServiceProvider.setPrefix('enetwork_mobile_');
  }
]);

app.controller("AppVersionCtrl", [
  '$scope', '$injector', function($scope, $injector) {
    if (window.cordova != null) {
      return window.cordova.getAppVersion(function(version) {
        return $scope.app_version = version;
      });
    } else {
      return $scope.app_version = "On Web";
    }
  }
]);

app.controller("RemindConfirmingRegistrationCtrl", [
  '$scope', 'Constants', function($scope, Constants) {
    return $scope.domain = Constants.domain;
  }
]);

app.directive('articleLink', [
  function() {
    return {
      restrict: 'A',
      link: function(scope, element, attrs) {
        return element.attr('href', '#/lessons/' + attrs.articleId);
      }
    };
  }
]);

app.directive('focus', [
  '$timeout', function($timeout) {
    return {
      restrict: 'A',
      scope: {
        focus: '='
      },
      link: function(scope, element, attrs) {
        return scope.$watch('focus', function() {
          return $timeout(function() {
            return element[0].focus();
          }, 500);
        });
      }
    };
  }
]);

app.directive('fullPage', [
  '$timeout', function($timeout) {
    return {
      restrict: 'A',
      link: function(scope, element) {
        var resize_to_full;
        resize_to_full = function() {
          var top_navbar, viewport_height;
          top_navbar = 44;
          viewport_height = $(window).height();
          return element.css({
            height: viewport_height - top_navbar
          }).show();
        };
        $(window).on('resize.enetwork load.enetwork', function() {
          return resize_to_full();
        });
        scope.$on("$destroy", function() {
          return $(window).off('resize.enetwork load.enetwork');
        });
        return resize_to_full();
      }
    };
  }
]);

app.directive('illustratingImageLink', [
  function() {
    return {
      restrict: 'A',
      link: function(scope, element, attrs) {
        return element.on('click', function() {
          return window.open("https://www.google.com/search?safe=active&tbm=isch&q=" + attrs.searchKey, '_self');
        });
      }
    };
  }
]);

app.directive('nativeTransition', [
  '$ionicGesture', '$ionicPlatform', function($ionicGesture, $ionicPlatform) {
    return {
      restrict: 'A',
      link: function(scope, element, attrs) {
        return $ionicGesture.on('tap', (function(e) {
          var direction, transitiontype;
          direction = attrs.direction;
          transitiontype = attrs.transitiontype;
          switch (transitiontype) {
            case 'slide':
              return window.plugins.nativepagetransitions.slide({
                'direction': direction
              }, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
            case 'flip':
              return window.plugins.nativepagetransitions.flip({
                'direction': direction
              }, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
            case 'fade':
              return window.plugins.nativepagetransitions.fade({}, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
            case 'drawer':
              return window.plugins.nativepagetransitions.drawer({
                'origin': direction,
                'action': 'open'
              }, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
            case 'curl':
              return window.plugins.nativepagetransitions.curl({
                'direction': direction
              }, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
            default:
              return window.plugins.nativepagetransitions.slide({
                'direction': direction
              }, (function(msg) {}), function(msg) {
                return serverLogger.log('transition error: ' + msg);
              });
          }
        }), element);
      }
    };
  }
]);

app.directive('newLevelModal', [
  '$ionicModal', function($ionicModal) {
    return {
      restrict: 'E',
      scope: {
        visible: '=',
        new_level: '=newLevel'
      },
      link: function(scope, element, attrs) {
        return $ionicModal.fromTemplateUrl('templates/new_level_modal.html', {
          scope: scope,
          animation: 'slide-in-up'
        }).then(function(modal) {
          scope.$on('$destroy', function() {
            return modal.remove();
          });
          scope.$on('modal.hidden', function() {
            return scope.visible = false;
          });
          scope.$on('modal.removed', function() {
            return scope.visible = false;
          });
          scope.$watch('visible', function(value) {
            if (value == null) {
              return;
            }
            return modal[value ? 'show' : 'hide']();
          });
          return scope.hide_modal = function() {
            return modal.hide();
          };
        });
      }
    };
  }
]);

app.directive('showLevel', [
  function() {
    return {
      restrict: 'E',
      templateUrl: 'templates/show_level.html',
      replace: true,
      scope: {
        data: '='
      },
      link: function(scope, element, attrs) {
        var update_level;
        scope.$watch('data', (function() {
          return update_level();
        }), true);
        return update_level = function() {
          if (scope.data != null) {
            return scope.current_level = scope.data.around_levels[1];
          }
        };
      }
    };
  }
]);

app.directive('teaserUpdateModal', [
  '$ionicModal', 'httpApi', '$timeout', function($ionicModal, httpApi, $timeout) {
    return {
      restrict: 'E',
      scope: {
        visible: '=',
        data: '='
      },
      link: function(scope, element, attrs) {
        scope.teasers = [];
        return httpApi.get("friend_teasers").then(function(response) {
          scope.teasers = response.data;
          return $ionicModal.fromTemplateUrl('templates/teaser_update_modal.html', {
            scope: scope,
            animation: 'slide-in-up'
          }).then(function(modal) {
            var update_teaser;
            scope.$on('$destroy', function() {
              return modal.remove();
            });
            scope.$on('modal.hidden', function() {
              if (scope.visible) {
                scope.visible = false;
                return update_teaser();
              }
            });
            scope.$on('modal.removed', function() {
              return scope.visible = false;
            });
            scope.$watch('visible', function(value) {
              if (value) {
                modal.show();
                return $timeout(function() {
                  if (scope.data.selected_teaser_id == null) {
                    return scope.data.selected_teaser_id = scope.teasers[0].id;
                  }
                });
              } else {
                return modal.hide();
              }
            });
            scope.hide_modal = function() {
              return modal.hide();
            };
            return update_teaser = function() {
              return httpApi.post(attrs.updateTeaserPath.replace('(action_id)', scope.data.action_id), {
                teaser_id: scope.data.selected_teaser_id
              });
            };
          });
        });
      }
    };
  }
]);

app.directive('translator', function() {
  return {
    restrict: 'C',
    replace: true,
    link: function(scope, element, attrs) {
      var $tooltip_trigger;
      element.append($('<div>').addClass('mark'));
      $tooltip_trigger = $('<div>').addClass('tooltip-trigger').attr('title', attrs.title);
      element.append($tooltip_trigger);
      element.attr('title', '');
      return $tooltip_trigger.powerTip({
        placement: 'nw-alt',
        fadeInTime: 0,
        offset: 8,
        smartPlacement: true
      });
    }
  };
});

app.factory('pushNotificationAndroid', [
  '$injector', function($injector) {
    var $cordovaPush, $rootScope, Constants, PushNotificationAndroid, pushNotificationCommon, serverLogger;
    $rootScope = $injector.get('$rootScope');
    serverLogger = $injector.get('serverLogger');
    pushNotificationCommon = $injector.get('pushNotificationCommon');
    Constants = $injector.get('Constants');
    $cordovaPush = $rootScope.push_notification_test ? $injector.get('pushNotificationAndroidMock') : $injector.get('$cordovaPush');
    PushNotificationAndroid = (function() {
      function PushNotificationAndroid() {}

      PushNotificationAndroid.prototype.events_unregistering_handler = null;

      PushNotificationAndroid.prototype.register_key = function() {
        return $cordovaPush.register({
          "senderID": Constants.android_sender_id
        }).then(function(result) {
          return serverLogger.log("Register push notification succeeded on android (senderId: " + Constants.android_sender_id + ") : " + result);
        }, function(error) {
          return serverLogger.log("Error registering push notification on android: " + error);
        });
      };

      PushNotificationAndroid.prototype.register_events = function() {
        return this.events_unregistering_handler = $rootScope.$on('$cordovaPush:notificationReceived', function(event, notification) {
          switch (notification.event) {
            case 'registered':
              if (notification.regid.length > 0) {
                serverLogger.log("Getting registration id: " + notification.regid);
                return pushNotificationCommon.save_device_key('android', notification.regid);
              }
              break;
            case 'message':
              console.log(JSON.stringify(notification));
              if (notification.foreground) {

              } else {

              }
              break;
            case 'error':
              return serverLogger.log('GCM error = ' + JSON.stringify(notification));
            default:
              return serverLogger.log('An unknown GCM event has occurred');
          }
        });
      };

      PushNotificationAndroid.prototype.unregister_events = function() {
        if (this.events_unregistering_handler != null) {
          return this.events_unregistering_handler();
        }
      };

      return PushNotificationAndroid;

    })();
    return new PushNotificationAndroid();
  }
]);

app.factory('pushNotificationAndroidMock', [
  '$injector', function($injector) {
    var $q, $rootScope, $timeout, PushNotificationAndroidMock, localStorageService, service;
    $rootScope = $injector.get('$rootScope');
    $q = $injector.get('$q');
    $timeout = $injector.get('$timeout');
    localStorageService = $injector.get('localStorageService');
    PushNotificationAndroidMock = (function() {
      function PushNotificationAndroidMock() {}

      PushNotificationAndroidMock.prototype.register = function() {
        var defered;
        defered = $q.defer();
        $timeout((function(_this) {
          return function() {
            if (Math.random() < 0.9) {
              defered.resolve("Randomly succeeded");
              return $timeout(function() {
                return _this.send_register_notification();
              }, 500);
            } else {
              return defered.reject("Randomly failed");
            }
          };
        })(this), 500);
        return defered.promise;
      };

      PushNotificationAndroidMock.prototype.send_random_notification = function() {
        var notification;
        notification = null;
        if (Math.random() < 0.5) {
          notification = this.message_notification();
        } else {
          notification = this.error_notification();
        }
        $rootScope.$broadcast('$cordovaPush:notificationReceived', notification);
        return $timeout((function(_this) {
          return function() {
            return _this.send_random_notification();
          };
        })(this), Math.ceil(Math.random() * 10000) + 50000);
      };

      PushNotificationAndroidMock.prototype.send_register_notification = function() {
        return $rootScope.$broadcast('$cordovaPush:notificationReceived', this.register_notification());
      };

      PushNotificationAndroidMock.prototype.register_notification = function() {
        var device_key;
        device_key = localStorageService.get('device_key');
        if (device_key == null) {
          device_key = 'android_' + Math.random();
          localStorageService.set('device_key', device_key);
        }
        return {
          event: 'registered',
          regid: device_key
        };
      };

      PushNotificationAndroidMock.prototype.message_notification = function() {
        return {
          event: 'message',
          message: 'A message from cordova push mock for android',
          msgcnt: Math.ceil(Math.random() * 100)
        };
      };

      PushNotificationAndroidMock.prototype.error_notification = function() {
        return {
          event: 'error',
          msg: 'An error from cordova push mock for android'
        };
      };

      return PushNotificationAndroidMock;

    })();
    service = new PushNotificationAndroidMock();
    $timeout(function() {
      return service.send_random_notification();
    }, 1000);
    return service;
  }
]);

app.factory('pushNotificationCommon', [
  '$injector', function($injector) {
    var $ionicPlatform, $rootScope, PushNotificationCommon, date, httpApi, localStorageService, serverLogger;
    $rootScope = $injector.get('$rootScope');
    httpApi = $injector.get('httpApi');
    localStorageService = $injector.get('localStorageService');
    serverLogger = $injector.get('serverLogger');
    $ionicPlatform = $injector.get('$ionicPlatform');
    date = $injector.get('date');
    PushNotificationCommon = (function() {
      function PushNotificationCommon() {}

      PushNotificationCommon.prototype.save_device_key = function(platform, key, force_save) {
        var ref, ref1, ref2;
        if (typeof console !== "undefined" && console !== null) {
          console.log('Saving device key');
        }
        force_save = force_save || false;
        if (!this.already_registered_for_current_user(key) || force_save) {
          if (typeof console !== "undefined" && console !== null) {
            console.log('Saving device key to server');
          }
          return this.send_device_key_to_server((ref = $rootScope.currentUser) != null ? ref.id : void 0, platform, key, (ref1 = this.get_device_key()) != null ? ref1.key : void 0);
        } else {
          return this.store_device_key((ref2 = $rootScope.currentUser) != null ? ref2.id : void 0, platform, key);
        }
      };

      PushNotificationCommon.prototype.already_registered_for_current_user = function(key) {
        var device_key, ref;
        device_key = this.get_device_key();
        return (device_key != null) && ((ref = $rootScope.currentUser) != null ? ref.id : void 0) === device_key.user_id && key === device_key.key;
      };

      PushNotificationCommon.prototype.give_device_key_to_current_user = function() {
        var device_key, ref, ref1;
        device_key = this.get_device_key();
        return this.send_device_key_to_server((ref = $rootScope.currentUser) != null ? ref.id : void 0, device_key.platform, device_key.key, (ref1 = this.get_device_key()) != null ? ref1.key : void 0);
      };

      PushNotificationCommon.prototype.current_user_matches_registered_user = function() {
        var ref, ref1;
        return (this.get_device_key() != null) && ((ref = $rootScope.currentUser) != null ? ref.id : void 0) === ((ref1 = this.get_device_key()) != null ? ref1.user_id : void 0);
      };

      PushNotificationCommon.prototype.already_registered = function() {
        return this.get_device_key() != null;
      };

      PushNotificationCommon.prototype.device_key_expired = function() {
        return date.current_timestamp() > this.get_device_key().valid_until;
      };

      PushNotificationCommon.prototype.get_device_key = function() {
        return localStorageService.get('registered_device_key');
      };

      PushNotificationCommon.prototype.store_device_key = function(user_id, platform, key) {
        if (typeof console !== "undefined" && console !== null) {
          console.log('storing device key to local storage');
        }
        return localStorageService.set('registered_device_key', {
          user_id: user_id,
          platform: platform,
          key: key,
          valid_until: date.add_days(date.current_timestamp(), 10)
        });
      };

      PushNotificationCommon.prototype.send_device_key_to_server = function(user_id, platform, key, old_key) {
        old_key = old_key || null;
        return httpApi.post('device_keys', {
          device_key: {
            user_id: user_id,
            platform: platform,
            key: key,
            old_key: old_key
          }
        }).then((function(_this) {
          return function(response) {
            return _this.store_device_key(user_id, platform, key);
          };
        })(this), function(response) {
          return serverLogger.log("Error saving device key, errors: " + JSON.stringify(response.data));
        });
      };

      return PushNotificationCommon;

    })();
    return new PushNotificationCommon();
  }
]);

app.factory('pushNotificationHandler', [
  '$injector', function($injector) {
    var $rootScope, Constants, PushNotificationHandler, httpApi, localStorageService;
    $rootScope = $injector.get('$rootScope');
    localStorageService = $injector.get('localStorageService');
    Constants = $injector.get('Constants');
    httpApi = $injector.get('httpApi');
    PushNotificationHandler = (function() {
      function PushNotificationHandler() {}

      PushNotificationHandler.prototype.init = function() {
        var push;
        if (window.PushNotification == null) {
          return;
        }
        push = PushNotification.init({
          android: {
            senderID: Constants.android_sender_id
          },
          ios: {
            alert: 'true',
            badge: true,
            sound: 'false'
          },
          windows: {}
        });
        push.on('registration', (function(_this) {
          return function(data) {
            if (_this.device_key_changed(data.registrationId) || _this.user_changed()) {
              return _this.send_device_key_to_server(data.registrationId);
            }
          };
        })(this));
        push.on('notification', function(data) {
          return console.log(data);
        });
        return push.on('error', function(error) {
          return serverLogger.log("Push notification error: " + JSON.stringify(error));
        });
      };

      PushNotificationHandler.prototype.device_key_changed = function(key) {
        return this.get_stored_device_key().key !== key;
      };

      PushNotificationHandler.prototype.user_changed = function() {
        return this.get_stored_device_key().user_id !== $rootScope.currentUser.id;
      };

      PushNotificationHandler.prototype.get_stored_device_key = function() {
        return localStorageService.get('registered_device_key') || {};
      };

      PushNotificationHandler.prototype.send_device_key_to_server = function(key) {
        return httpApi.post('device_keys', {
          device_key: {
            user_id: $rootScope.currentUser.id,
            platform: this.get_platform(),
            key: key,
            old_key: this.get_stored_device_key().key
          }
        }).then((function(_this) {
          return function(response) {
            return _this.store_device_key($rootScope.currentUser.id, key);
          };
        })(this), function(error) {
          return serverLogger.log("Error saving device key, errors: " + JSON.stringify(error.data));
        });
      };

      PushNotificationHandler.prototype.store_device_key = function(user_id, key) {
        return localStorageService.set('registered_device_key', {
          user_id: user_id,
          key: key
        });
      };

      PushNotificationHandler.prototype.get_platform = function() {
        if (ionic.Platform.isIOS()) {
          return "ios";
        } else if (ionic.Platform.isAndroid()) {
          return "android";
        } else if (ionic.Platform.isWebView()) {
          return "webview";
        } else {
          return "unknown";
        }
      };

      return PushNotificationHandler;

    })();
    return new PushNotificationHandler();
  }
]);

app.factory('pushNotificationManager', [
  '$injector', function($injector) {
    var $ionicPlatform, $rootScope, $timeout, Constants, PushNotificationManager, pushNotificationCommon, serverLogger;
    $ionicPlatform = $injector.get('$ionicPlatform');
    $timeout = $injector.get('$timeout');
    $rootScope = $injector.get('$rootScope');
    serverLogger = $injector.get('serverLogger');
    Constants = $injector.get('Constants');
    pushNotificationCommon = $injector.get('pushNotificationCommon');
    PushNotificationManager = (function() {
      function PushNotificationManager() {}

      PushNotificationManager.prototype.key_registering_timeout_id = null;

      PushNotificationManager.prototype.events_registered = false;

      PushNotificationManager.prototype.push_notification_service = null;

      PushNotificationManager.prototype.register = function() {
        var ref;
        this.push_notification_service = this.get_push_notification_service();
        if (typeof console !== "undefined" && console !== null) {
          console.log('start notification push');
        }
        if (!this.events_registered) {
          if (typeof console !== "undefined" && console !== null) {
            console.log('Registering events');
          }
          if ((ref = this.push_notification_service) != null) {
            ref.register_events();
          }
          this.events_registered = true;
        }
        if (!pushNotificationCommon.already_registered() || pushNotificationCommon.device_key_expired() || Constants.run_on_test_device) {
          if (typeof console !== "undefined" && console !== null) {
            console.log('start registering device key');
          }
          if (this.key_registering_timeout_id != null) {
            $timeout(this.key_registering_timeout_id);
          }
          return this.key_registering_timeout_id = $timeout(((function(_this) {
            return function() {
              var ref1;
              return (ref1 = _this.push_notification_service) != null ? ref1.register_key() : void 0;
            };
          })(this)), 3000);
        } else if (!pushNotificationCommon.current_user_matches_registered_user()) {
          if (typeof console !== "undefined" && console !== null) {
            console.log('Assigning current key to current user');
          }
          return pushNotificationCommon.give_device_key_to_current_user();
        }
      };

      PushNotificationManager.prototype.unregister_events = function() {
        var ref;
        if (typeof console !== "undefined" && console !== null) {
          console.log("Unregistering events");
        }
        if ((ref = this.push_notification_service) != null) {
          ref.unregister_events();
        }
        return this.events_registered = false;
      };

      PushNotificationManager.prototype.get_push_notification_service = function() {
        if (ionic.Platform.isIOS()) {
          return serverLogger.log("App is viewed on IOS");
        } else if (ionic.Platform.isAndroid()) {
          serverLogger.log("App is viewed on Android");
          return $injector.get('pushNotificationAndroid');
        } else if (ionic.Platform.isWebView()) {
          return serverLogger.log("App is viewed on web");
        } else {
          $rootScope.push_notification_test = true;
          return $injector.get('pushNotificationAndroid');
        }
      };

      return PushNotificationManager;

    })();
    return new PushNotificationManager();
  }
]);

app.directive('shakable', [
  '$animate', '$timeout', function($animate, $timeout) {
    return {
      restrict: 'A',
      scope: {
        shake: '='
      },
      link: function(scope, element, attrs) {
        return scope.$watch('shake', function(value) {
          if (value) {
            $animate.addClass(element, 'on');
            return $timeout(function() {
              $animate.removeClass(element, 'on');
              return scope.shake = false;
            }, 700);
          }
        });
      }
    };
  }
]);

app.factory('soundHandler', [
  '$injector', function($injector) {
    var $cordovaFileTransfer, $q, $timeout, SoundHandler, serverLogger;
    if (window.cordova == null) {
      return $injector.get('soundHandlerWebTest');
    }
    $q = $injector.get('$q');
    $timeout = $injector.get('$timeout');
    serverLogger = $injector.get('serverLogger');
    $cordovaFileTransfer = $injector.get('$cordovaFileTransfer');
    SoundHandler = (function() {
      function SoundHandler() {}

      SoundHandler.prototype.sounds = {};

      SoundHandler.prototype.points = [];

      SoundHandler.prototype.playing_sound_key = null;

      SoundHandler.prototype.loaded_sound_count = 0;

      SoundHandler.prototype.options = {};

      SoundHandler.prototype.sound_path = '';

      SoundHandler.prototype.setup = function(options) {
        if (options == null) {
          options = {};
        }
        return this.options = options;
      };

      SoundHandler.prototype.register = function(points) {
        var i, len, point, ref, results;
        this._check_all_sound_media_to_release();
        this.loaded_sound_count = 0;
        this.points = points;
        ref = this.points;
        results = [];
        for (i = 0, len = ref.length; i < len; i++) {
          point = ref[i];
          results.push(this._register_sounds_for_point(point));
        }
        return results;
      };

      SoundHandler.prototype.play = function(point, play_example) {
        if (play_example == null) {
          play_example = false;
        }
        return this._play_sound(point, play_example);
      };

      SoundHandler.prototype._register_sounds_for_point = function(point) {
        var file_name, file_version, key, ref, ref1, url;
        if ((point.sound_id != null) && point.sound_id !== 0) {
          key = this._sound_key(point);
          file_version = Date.parse((ref = point.sound) != null ? ref.updated_at : void 0) / 1000;
          file_name = key + "_" + file_version + ".mp3";
          url = this.options.sound_path.replace('(sound_id)', point.sound_id).replace('(version)', file_version) + '.mp3';
          this._register_sound(key, url, file_name);
        }
        if ((point.main_example != null) && (point.main_example.sound_id != null) && point.main_example.sound_id !== 0) {
          key = this._example_sound_key(point);
          file_version = Date.parse((ref1 = point.main_example.sound) != null ? ref1.updated_at : void 0) / 1000;
          file_name = key + "_" + file_version + ".mp3";
          url = this.options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)', file_version) + '.mp3';
          return this._register_sound(key, url, file_name);
        }
      };

      SoundHandler.prototype._register_sound = function(key, url, file_name) {
        var file_path;
        file_path = cordova.file.cacheDirectory + '/' + file_name;
        return this._check_file(cordova.file.cacheDirectory, file_name).then((function(_this) {
          return function() {
            return _this.sounds[key] = new Media(file_path);
          };
        })(this), (function(_this) {
          return function() {
            return $cordovaFileTransfer.download(url, file_path, {}, true).then(function() {
              return _this.sounds[key] = new Media(file_path);
            });
          };
        })(this));
      };

      SoundHandler.prototype._check_all_sound_media_to_release = function() {
        var key, results;
        results = [];
        for (key in this.sounds) {
          results.push(this._check_sound_media_to_release(key));
        }
        return results;
      };

      SoundHandler.prototype._check_sound_media_to_release = function(key) {
        if (this.sounds[key] == null) {
          return;
        }
        return this.sounds[key].getCurrentPosition((function(_this) {
          return function(position) {
            if (position <= 0) {
              return _this._release_sound_media(key);
            } else {
              return $timeout(function() {
                return _this._check_sound_media_to_release(key);
              }, 5000);
            }
          };
        })(this), (function(_this) {
          return function(error) {
            return _this._release_sound_media(key);
          };
        })(this));
      };

      SoundHandler.prototype._release_sound_media = function(key) {
        this.sounds[key].release();
        return delete this.sounds[key];
      };

      SoundHandler.prototype._play_sound = function(point, play_example) {
        var ref, ref1, sound_key;
        sound_key = play_example === true ? this._example_sound_key(point) : this._sound_key(point);
        if ((ref = this.sounds[this.playing_sound_key]) != null) {
          ref.stop();
        }
        if ((ref1 = this.sounds[sound_key]) != null) {
          ref1.play();
        }
        return this.playing_sound_key = sound_key;
      };

      SoundHandler.prototype._sound_key = function(point) {
        return 'sound_' + point.id;
      };

      SoundHandler.prototype._example_sound_key = function(point) {
        return 'example_sound_' + point.id;
      };

      SoundHandler.prototype._check_file = function(path, file) {
        var directory, err, error1, q;
        q = $q.defer();
        if (/^\//.test(file)) {
          q.reject('directory cannot start with /');
        }
        try {
          directory = path + file;
          $window.resolveLocalFileSystemURL(directory, (function(fileSystem) {
            if (fileSystem.isFile === true) {
              q.resolve(fileSystem);
            } else {
              q.reject({
                code: 13,
                message: 'input is not a file'
              });
            }
          }), function(error) {
            error.message = "Error with code: " + error.code;
            q.reject(error);
          });
        } catch (error1) {
          err = error1;
          err.message = "Error with code: " + err.code;
          q.reject(err);
        }
        return q.promise;
      };

      return SoundHandler;

    })();
    return new SoundHandler();
  }
]);

app.factory('soundHandlerWebTest', [
  '$injector', function($injector) {
    var SoundHandlerWebTest;
    SoundHandlerWebTest = (function() {
      function SoundHandlerWebTest() {}

      SoundHandlerWebTest.prototype.sounds = {};

      SoundHandlerWebTest.prototype.points = [];

      SoundHandlerWebTest.prototype.playing_sound_key = null;

      SoundHandlerWebTest.prototype.loaded_sound_count = 0;

      SoundHandlerWebTest.prototype.options = {};

      SoundHandlerWebTest.prototype.sound_path = '';

      SoundHandlerWebTest.prototype.setup = function(options) {
        if (options == null) {
          options = {};
        }
        return this.options = options;
      };

      SoundHandlerWebTest.prototype.register = function(points) {
        var i, len, point, ref, results;
        this._release_all_registered_sounds();
        this.loaded_sound_count = 0;
        this.points = points;
        ref = this.points;
        results = [];
        for (i = 0, len = ref.length; i < len; i++) {
          point = ref[i];
          results.push(this._register_sounds_for_point(point));
        }
        return results;
      };

      SoundHandlerWebTest.prototype.play = function(point, play_example) {
        if (play_example == null) {
          play_example = false;
        }
        return this._play_sound(point, play_example);
      };

      SoundHandlerWebTest.prototype._register_sounds_for_point = function(point) {
        var file_name, file_version, key, ref, ref1, url;
        if ((point.sound_id != null) && point.sound_id !== 0) {
          key = this._sound_key(point);
          file_version = Date.parse((ref = point.sound) != null ? ref.updated_at : void 0) / 1000;
          file_name = key + "_" + file_version + ".mp3";
          url = this.options.sound_path.replace('(sound_id)', point.sound_id).replace('(version)', file_version) + '.mp3';
          this._register_sound(key, url);
        }
        if ((point.main_example != null) && (point.main_example.sound_id != null) && point.main_example.sound_id !== 0) {
          key = this._example_sound_key(point);
          file_version = Date.parse((ref1 = point.main_example.sound) != null ? ref1.updated_at : void 0) / 1000;
          file_name = key + "_" + file_version + ".mp3";
          url = this.options.sound_path.replace('(sound_id)', point.main_example.sound_id).replace('(version)', file_version) + '.mp3';
          return this._register_sound(key, url);
        }
      };

      SoundHandlerWebTest.prototype._register_sound = function(key, url) {
        var audio;
        audio = new Audio();
        audio.src = url;
        audio.preload = 'auto';
        audio.mozAudioChannelType = 'content';
        return this.sounds[key] = audio;
      };

      SoundHandlerWebTest.prototype._play_sound = function(point, play_example) {
        var ref, sound_key;
        sound_key = play_example === true ? this._example_sound_key(point) : this._sound_key(point);
        if (this.sounds[this.playing_sound_key] != null) {
          this.sounds[this.playing_sound_key].pause();
          this.sounds[this.playing_sound_key].currentTime = 0;
        }
        if ((ref = this.sounds[sound_key]) != null) {
          ref.play();
        }
        return this.playing_sound_key = sound_key;
      };

      SoundHandlerWebTest.prototype._sound_key = function(point) {
        return 'sound_' + point.id;
      };

      SoundHandlerWebTest.prototype._example_sound_key = function(point) {
        return 'example_sound_' + point.id;
      };

      SoundHandlerWebTest.prototype._release_all_registered_sounds = function() {
        var key, results;
        results = [];
        for (key in this.sounds) {
          results.push(delete this.sounds[key]);
        }
        return results;
      };

      return SoundHandlerWebTest;

    })();
    return new SoundHandlerWebTest();
  }
]);



app.config([
  'AuthProvider', 'Constants', function(AuthProvider, Constants) {
    AuthProvider.loginPath(Constants.api_endpoint + 'sessions');
    AuthProvider.logoutPath(Constants.api_endpoint + 'sessions/detroy');
    return AuthProvider.registerPath(Constants.api_endpoint + 'users');
  }
]);

app.config([
  'flashProvider', function(flashProvider) {
    flashProvider.errorClassnames.push("alert-danger");
    flashProvider.warnClassnames.push("alert-warning");
    flashProvider.infoClassnames.push("alert-info");
    return flashProvider.successClassnames.push("alert-success");
  }
]);

app.config([
  "$httpProvider", function($httpProvider) {
    $httpProvider.defaults.useXDomain = true;
    delete $httpProvider.defaults.headers.common["X-Requested-With"];
    $httpProvider.defaults.headers.common["Accept"] = "application/json";
    return $httpProvider.defaults.headers.common["Content-Type"] = "application/json";
  }
]);

app.config([
  '$stateProvider', '$urlRouterProvider', function($stateProvider, $urlRouterProvider) {
    var wait_cordova;
    wait_cordova = [
      '$injector', function($injector) {
        var deferred;
        if ($injector.has('$ionicPlatform')) {
          deferred = $injector.get('$q').defer();
          $injector.get('$ionicPlatform').ready(function() {
            return deferred.resolve();
          });
          return deferred.promise;
        }
      }
    ];
    $stateProvider.state('logged', {
      abstract: true,
      templateUrl: 'templates/layouts/logged.html',
      controller: 'LoggedLayoutCtrl',
      resolve: {
        cordova: wait_cordova,
        authenticate: [
          'gateKeeper', function(gateKeeper) {
            return gateKeeper.check();
          }
        ]
      }
    }).state('logged.review', {
      url: '/review',
      views: {
        'logged_content': {
          templateUrl: 'templates/review.html',
          controller: 'ReviewCtrl'
        }
      }
    }).state('logged.lesson', {
      url: '/lessons/:lesson_id?show_back',
      views: {
        'logged_content': {
          templateUrl: "templates/lesson.html",
          controller: 'LessonCtrl'
        }
      }
    }).state('logged.article', {
      url: '/articles/:lesson_id',
      views: {
        'logged_content': {
          templateUrl: "templates/lesson.html",
          controller: 'LessonShowCtrl'
        }
      }
    }).state('logged.friends', {
      url: '/friends',
      views: {
        'logged_content': {
          templateUrl: "templates/friends.html",
          controller: 'FriendsCtrl'
        }
      }
    }).state('logged.profile', {
      url: '/profile',
      views: {
        'logged_content': {
          templateUrl: "templates/profile.html",
          controller: 'ProfileCtrl'
        }
      }
    }).state('logged.version', {
      url: '/version',
      views: {
        'logged_content': {
          templateUrl: "templates/app_version.html",
          controller: 'AppVersionCtrl'
        }
      }
    }).state('logged.points', {
      url: '/points',
      views: {
        'logged_content': {
          templateUrl: "templates/points.html",
          controller: 'PointsCtrl'
        }
      }
    }).state('logged.add_point', {
      url: '/add_point?content',
      views: {
        'logged_content': {
          templateUrl: "templates/point.html",
          controller: 'PointCtrl'
        }
      }
    }).state('logged.edit_point', {
      url: '/edit_point?point_id',
      views: {
        'logged_content': {
          templateUrl: "templates/point.html",
          controller: 'PointCtrl'
        }
      }
    }).state('anonymous', {
      abstract: true,
      templateUrl: 'templates/layouts/anonymous.html',
      resolve: {
        cordova: wait_cordova
      }
    }).state('anonymous.login', {
      url: '/login?email',
      views: {
        'anonymous_content': {
          templateUrl: 'templates/login.html',
          controller: 'LoginCtrl'
        }
      }
    }).state('anonymous.register', {
      url: '/register?show_back',
      views: {
        'anonymous_content': {
          templateUrl: 'templates/register.html',
          controller: 'RegisterCtrl'
        }
      }
    }).state('anonymous.recover_password', {
      url: '/recover_password?email&show_back',
      views: {
        'anonymous_content': {
          templateUrl: 'templates/recover_password.html',
          controller: 'RecoverPasswordCtrl'
        }
      }
    }).state('anonymous.test', {
      url: '/test',
      views: {
        'anonymous_content': {
          templateUrl: 'templates/test.html',
          controller: 'TestCtrl'
        }
      }
    });
    return $urlRouterProvider.otherwise('/points');
  }
]);

app.controller('FriendsCtrl', [
  '$scope', 'httpApi', function($scope, httpApi) {
    return httpApi.get('users/friends').then(function(response) {
      return $scope.friends = response.data;
    });
  }
]);

app.controller('LessonCtrl', [
  '$scope', '$stateParams', 'httpApi', function($scope, $stateParams, httpApi) {
    return httpApi.get('/lessons/' + $stateParams.lesson_id).then(function(response) {
      return $scope.lesson = response.data;
    });
  }
]);

app.controller('LoggedLayoutCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $ionicPopup, $rootScope, $state, $window, Auth, deploy, platform, serverLogger;
    platform = $injector.get('platform');
    $state = $injector.get('$state');
    $rootScope = $injector.get('$rootScope');
    Auth = $injector.get('Auth');
    $window = $injector.get('$window');
    serverLogger = $injector.get('serverLogger');
    $scope.logout = function() {
      if (platform.is_mobile_app()) {
        $injector.get('$ionicLoading').show({
          template: '<ion-spinner></ion-spinner>'
        });
      }
      return Auth.logout().then(function() {
        if (platform.is_mobile_app()) {
          $injector.get('$ionicLoading').hide();
        }
        $rootScope.currentUser = {};
        $state.go('anonymous.login');
        return $window.location.reload(true);
      });
    };
    if (platform.is_mobile_app()) {
      $injector.get('pushNotificationHandler').init();
      $ionicPopup = $injector.get('$ionicPopup');
      deploy = new Ionic.Deploy();
      if ($rootScope.currentUser.user_type === 'tester') {
        deploy.setChannel("staging");
      } else if ($rootScope.currentUser.user_type === 'new_change_eager') {
        deploy.setChannel("eager");
      }
      $scope.doUpdate = function() {
        $scope.showUpdatingProgress();
        return deploy.update().then((function(res) {}), (function(err) {
          return serverLogger.log('Ionic Deploy: Update error!');
        }), function(prog) {
          return $scope.setUpdatingProgressValue(prog);
        });
      };
      $scope.checkForUpdates = function() {
        return deploy.check().then((function(hasUpdate) {
          if (hasUpdate) {
            return $scope.showUpdatePopup();
          }
        }), function(err) {
          return serverLogger.log('Ionic Deploy: Unable to check for updates: ' + err);
        });
      };
      $scope.showUpdatePopup = function() {
        var updatePopup;
        return updatePopup = $ionicPopup.show({
          title: 'Ứng dụng có phiên bản mới.',
          subTitle: 'Xin vui lòng cập nhật!',
          scope: $scope,
          buttons: [
            {
              text: 'Cập Nhật',
              type: 'button-positive',
              onTap: function(e) {
                updatePopup.close();
                return $scope.doUpdate();
              }
            }
          ]
        });
      };
      $scope.showUpdatingProgress = function() {
        $scope.progressval = 0;
        return $injector.get('$ionicLoading').show({
          scope: $scope,
          template: '<progress max="100" value="{{ progressval }}" style="width: 150px"> </progress>'
        });
      };
      $scope.setUpdatingProgressValue = function(value) {
        if (value >= 100) {
          return $injector.get('$ionicLoading').hide();
        } else {
          return $scope.progressval = value;
        }
      };
      return $scope.checkForUpdates();
    }
  }
]);

app.controller('LoginCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $rootScope, $state, $stateParams, Auth, flash, reset, serverLogger;
    $rootScope = $injector.get('$rootScope');
    $state = $injector.get('$state');
    $stateParams = $injector.get('$stateParams');
    Auth = $injector.get('Auth');
    flash = $injector.get('flash');
    serverLogger = $injector.get('serverLogger');
    $scope.user = {
      email: $stateParams.email,
      password: ''
    };
    $scope.logging = false;
    $scope.login = function() {
      flash.dismiss();
      $scope.logging = true;
      return Auth.login($scope.user).then(function(user) {
        reset(true);
        return $state.go('logged.review');
      }).then((function() {}), function(error) {
        reset();
        if (error.status === 401) {
          return flash.error = error.data[0];
        }
      });
    };
    return reset = function(all) {
      all = all || false;
      $scope.logging = false;
      $scope.user.password = '';
      if (all) {
        return $scope.user.email = '';
      }
    };
  }
]);

app.controller('PointCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $stateParams, flash, httpApi, point_id, reset;
    httpApi = $injector.get('httpApi');
    flash = $injector.get('flash');
    $stateParams = $injector.get('$stateParams');
    point_id = $stateParams.point_id;
    $scope.edit_mode = point_id != null;
    if ($scope.edit_mode) {
      httpApi.get('points/' + point_id + '/edit').then(function(response) {
        $scope.point = response.data;
        $scope.point.main_example_attributes = {};
        $scope.point.main_example_attributes.content = $scope.point.main_example.content;
        return $scope.point.main_example_attributes.meaning = $scope.point.main_example.meaning;
      });
    } else {
      $scope.point = {
        content: $stateParams.content,
        main_example_attributes: {
          content: ''
        }
      };
    }
    httpApi.get('points/types').then(function(response) {
      return $scope.point_types = response.data;
    });
    $scope.submit = function() {
      var method, url;
      flash.dismiss(':all');
      $scope.saving = true;
      url = "points/" + ($scope.edit_mode ? point_id : '');
      method = $scope.edit_mode ? 'put' : 'post';
      return httpApi({
        url: url,
        method: method,
        data: {
          point: $scope.point
        }
      }).then(function(response) {
        flash.info = response.data.message;
        if (!$scope.edit_mode) {
          return reset();
        }
      }, function(error) {
        console.log(error.status);
        if (error.status === 422 || error.status === 401) {
          return flash.error = error.data.message;
        }
      })["finally"](function() {
        return $scope.saving = false;
      });
    };
    return reset = function() {
      return $scope.point = {
        content: '',
        main_example_attributes: {
          content: ''
        }
      };
    };
  }
]);

app.controller('PointsCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $location, httpApi, localStorageService, platform;
    httpApi = $injector.get('httpApi');
    $location = $injector.get('$location');
    localStorageService = $injector.get('localStorageService');
    platform = $injector.get('platform');
    localStorageService.bind($scope, "search", {
      search_in: 'all',
      content: ''
    });
    $scope.result = {};
    if (platform.is_mobile_app) {
      $scope.set_search_in = function(search_in) {
        $scope.search.search_in = search_in;
        return $scope.do_search();
      };
    }
    $scope.$on('$stateChangeSuccess', function(event, toState, toParams, fromState, fromParams) {
      if (toState.name === 'logged.points') {
        return $scope.do_search();
      }
    });
    httpApi.get('points/types').then(function(response) {
      return $scope.point_types = response.data;
    });
    $scope.do_search = function() {
      $scope.result.points = [];
      $scope.search.page = 1;
      $scope.there_are_more = true;
      $scope.searching = true;
      return httpApi.get('points', {
        params: $scope.search
      }).then(function(response) {
        $scope.there_are_more = response.data.there_are_more;
        return $scope.result.points = response.data.points;
      })["finally"](function() {
        return $scope.searching = false;
      });
    };
    $scope.load_more = function() {
      if (!$scope.searching && !$scope.loading_more && $scope.there_are_more) {
        $scope.search.page += 1;
        $scope.loading_more = true;
        return httpApi.get('points', {
          params: $scope.search
        }).then(function(response) {
          $scope.there_are_more = response.data.there_are_more;
          $scope.result.points = $scope.result.points.concat(response.data.points);
          return $scope.$broadcast('scroll.infiniteScrollComplete');
        })["finally"](function() {
          return $scope.loading_more = false;
        });
      }
    };
    $scope.add_point_to_bag = function(point) {
      $scope.adding_point = point;
      return httpApi.post('users/add_point_to_bag', {
        point_id: point.id
      }).then(function() {
        return point.is_in_bag = true;
      })["finally"](function() {
        return $scope.adding_point = null;
      });
    };
    $scope.remove_point_from_bag = function(point) {
      $scope.removing_point = point;
      return httpApi.put('users/remove_point_from_bag', {
        point_id: point.id
      }).then(function() {
        return point.is_in_bag = false;
      })["finally"](function() {
        return $scope.removing_point = null;
      });
    };
    $scope.destroy = function(point) {
      $scope.destroying_point = point;
      return httpApi["delete"]('points/' + point.id).then(function() {
        return $scope.result.points.splice($scope.result.points.indexOf(point), 1);
      })["finally"](function() {
        return $scope.destroying_point = null;
      });
    };
    $scope.edit = function(point) {
      return $location.url('edit_point?point_id=' + point.id);
    };
    return $scope.add_new_point = function() {
      return $location.url('add_point?content=' + $scope.search.content);
    };
  }
]);

app.controller('ProfileCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $rootScope, Auth, Uploader, flash, httpApi;
    $rootScope = $injector.get('$rootScope');
    Uploader = $injector.get('Uploader');
    Auth = $injector.get('Auth');
    flash = $injector.get('flash');
    httpApi = $injector.get('httpApi');
    httpApi.get('users/' + $rootScope.currentUser.id).then(function(response) {
      return $scope.user = response.data;
    });
    return $scope.update = function() {
      flash.dismiss(':all');
      $scope.updating = true;
      return Uploader.upload({
        url: "users/update_profile",
        data: {
          user: $scope.user
        }
      }).then(function(response) {
        $scope.updating = false;
        $scope.user = response.data.current_user;
        $rootScope.currentUser = $scope.user;
        return flash.info = response.data.message;
      }, function(error) {
        $scope.updating = false;
        if (error.status === 422) {
          return flash.error = error.data.message;
        }
      });
    };
  }
]);

app.controller('RecoverPasswordCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $location, $state, $stateParams, flash, httpApi;
    $location = $injector.get('$location');
    $state = $injector.get('$state');
    $stateParams = $injector.get('$stateParams');
    httpApi = $injector.get('httpApi');
    flash = $injector.get('flash');
    $scope.user = {
      email: $stateParams.email
    };
    return $scope.submit = function() {
      $scope.recovering = true;
      flash.dismiss(':all');
      return httpApi.post("users/recover_password", {
        email: $scope.user.email
      }).then(function() {
        $scope.recovering = false;
        flash.next.info = 'Mật khẩu mới đã được gửi đến email của bạn.';
        return $state.go('^.login', {
          email: $scope.user.email
        });
      }, function(error) {
        if (error.status === 422) {
          flash.error = error.data.message;
        }
        return $scope.recovering = false;
      });
    };
  }
]);

app.controller('RegisterCtrl', [
  '$scope', '$state', 'httpApi', 'flash', function($scope, $state, httpApi, flash) {
    var reset;
    $scope.user = {
      last_name: ''
    };
    $scope.submit = function() {
      $scope.registering = true;
      flash.dismiss(':all');
      return httpApi.post("users", {
        user: $scope.user
      }).then(function() {
        flash.next.info = 'Đăng kí thành công, thông tin tài khoản đã được gửi đến email của bạn.';
        $state.go('^.login', {
          email: $scope.user.email
        });
        return reset();
      }, function(error) {
        if (error.status === 422) {
          flash.error = error.data.message;
        }
        return $scope.registering = false;
      });
    };
    return reset = function() {
      $scope.registering = false;
      return $scope.user = {
        last_name: ''
      };
    };
  }
]);

app.controller('ReviewCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $filter, $state, $timeout, Auth, Constants, change_phase, check_grammar_answer, check_spelling, check_translating, clear_grammar_answer_statuses, current_point, detect_if_reviewing_points_are_submited_somewhere_else, display_point, finish_review, httpApi, init_page, init_review, invalidPointDetector, is_current_phase_first_phase, load_review_data_from_server, next_phase, no_points, phases, platform, play_sound, register_sounds, restore_review_data, reviewDataStorer, reviewTracker, review_data_available_in_local_storage, right_answer_exist, serverLogger, set_correct_grammar_answer, set_up_watches_and_subscribers, shake_review_pane, soundHandler, spelling_correct, spelling_empty, store_review_data, switch_to_learning_mode, switch_to_reviewing_early_mode, translating_correct;
    $timeout = $injector.get('$timeout');
    $filter = $injector.get('$filter');
    $state = $injector.get('$state');
    reviewTracker = $injector.get('reviewTracker');
    soundHandler = $injector.get('soundHandler');
    serverLogger = $injector.get('serverLogger');
    httpApi = $injector.get('httpApi');
    Auth = $injector.get('Auth');
    Constants = $injector.get('Constants');
    platform = $injector.get('platform');
    invalidPointDetector = $injector.get('invalidPointDetector');
    reviewDataStorer = $injector.get('reviewDataStorer');
    phases = {
      reviewing: ['spelling', 'translating', 'speaking'],
      reviewing_early: ['spelling', 'translating', 'speaking'],
      learning: ['spelling', 'grammar', 'speaking']
    };
    init_page = function() {
      $scope.review = {};
      $scope.states = {};
      $scope.states.spelling = '';
      $scope.states.mode = $scope.phases = null;
      $scope.review_active = false;
      soundHandler.setup({
        sound_path: Constants.api_endpoint + 'sounds/(sound_id)/(version)'
      });
      if (review_data_available_in_local_storage()) {
        restore_review_data();
      } else {
        load_review_data_from_server();
      }
      return set_up_watches_and_subscribers();
    };
    set_up_watches_and_subscribers = function() {
      return $scope.$watch("states", function() {
        if ($scope.review_active) {
          return store_review_data();
        }
      }, true);
    };
    load_review_data_from_server = function() {
      return httpApi.get('/user_points/init_review').then(function(response) {
        $scope.states.mode = response.data.mode;
        $scope.phases = phases[$scope.states.mode];
        $scope.level_data = {
          around_levels: response.data.around_levels,
          current_score: response.data.score
        };
        $scope.due_points = response.data.due_points;
        $scope.total_points = response.data.total_points;
        $scope.states.current_phase = $scope.phases[0];
        $scope.states.show_reminding = false;
        return init_review({
          points: response.data.points
        });
      });
    };
    init_review = function(data, show_current_point) {
      if (show_current_point == null) {
        show_current_point = true;
      }
      reviewTracker.reset(data, change_phase);
      register_sounds();
      $scope.review_active = true;
      $scope.enable_window_keyup();
      if (show_current_point) {
        return display_point(current_point());
      }
    };
    finish_review = function() {
      if (no_points()) {
        return;
      }
      $scope.review_active = false;
      $scope.disable_window_keyup();
      return httpApi.post('/user_points/process_review', {
        reminded_times: reviewTracker.reminded_times(),
        mode: $scope.states.mode
      }).then((function(_this) {
        return function(response) {
          var process_result;
          response = response.data;
          $scope.due_points = response.due_points;
          if (response.learnt_points != null) {
            $scope.total_points += response.learnt_points;
          }
          if (response.due_points > 0) {
            init_review({
              points: response.points
            });
          } else {
            if (response.new_points.length > 0) {
              if ($scope.states.mode === 'reviewing') {
                switch_to_learning_mode();
              }
              init_review({
                points: response.new_points
              });
            } else {
              if ($scope.states.mode === 'learning') {
                switch_to_reviewing_early_mode();
              }
              init_review({
                points: response.points
              });
            }
          }
          $scope.review_active = true;
          process_result = response.process_review_result;
          if (process_result.level_changed !== 0) {
            $scope.level_data.around_levels = response.around_levels;
          }
          if (process_result.level_changed === 1) {
            $scope.new_level = response.around_levels[1];
            $scope.show_new_level();
          } else if (process_result.overcome_friends.length > 0) {
            $scope.teaser_data = {
              action_id: process_result.action_id,
              friend_names: process_result.overcome_friends
            };
            $scope.show_teaser_updater();
          }
          return $scope.level_data.current_score = response.score;
        };
      })(this));
    };
    $scope.show_teaser_updater = function() {
      return $scope.review.teaser_updater_shown = true;
    };
    $scope.show_new_level = function() {
      return $scope.review.new_level_shown = true;
    };
    $scope.refresh = function() {
      $scope.$broadcast('scroll.refreshComplete');
      $scope.review_active = false;
      return load_review_data_from_server();
    };
    switch_to_learning_mode = function() {
      $scope.states.mode = 'learning';
      $scope.phases = phases[$scope.states.mode];
      return $scope.states.current_phase = $scope.phases[0];
    };
    switch_to_reviewing_early_mode = function() {
      $scope.states.mode = 'reviewing_early';
      $scope.phases = phases[$scope.states.mode];
      return $scope.states.current_phase = $scope.phases[0];
    };
    $scope.move_on_to_next_point = function() {
      $scope.states.show_reminding = false;
      if ($scope.states.current_phase === 'spelling') {
        check_spelling();
      } else if ($scope.states.current_phase === 'grammar') {
        check_grammar_answer();
      } else if ($scope.states.current_phase === 'translating') {
        check_translating();
      } else if ($scope.states.current_phase === 'speaking') {
        play_sound();
        display_point(reviewTracker.next_point());
      }
      return invalidPointDetector.detect(current_point());
    };
    check_spelling = function() {
      if (spelling_empty() || spelling_correct()) {
        play_sound();
        display_point(reviewTracker.next_point());
        return $scope.states.spelling = '';
      } else {
        return shake_review_pane();
      }
    };
    check_translating = function() {
      if (spelling_empty() || translating_correct()) {
        display_point(reviewTracker.next_point());
        return $scope.states.spelling = '';
      } else {
        return shake_review_pane();
      }
    };
    spelling_empty = function() {
      return $scope.states.spelling === '';
    };
    spelling_correct = function() {
      return current_point().content.toLowerCase() === $scope.states.spelling.toLowerCase().replace(/\s+/g, ' ');
    };
    translating_correct = function() {
      return current_point().main_example.content.toLowerCase() === $scope.states.spelling.toLowerCase().replace(/\s+/g, ' ');
    };
    current_point = function() {
      return reviewTracker.current_point();
    };
    check_grammar_answer = function() {
      clear_grammar_answer_statuses();
      if ($scope.states.chosen_answer_id == null) {
        return shake_review_pane();
      } else if (right_answer_exist() && parseInt($scope.states.chosen_answer_id, 10) !== current_point().question.right_answer_id) {
        $scope.states.answer_with_wrong_status_id = $scope.states.chosen_answer_id;
        return shake_review_pane();
      } else {
        return display_point(reviewTracker.next_point());
      }
    };
    clear_grammar_answer_statuses = function() {
      $scope.states.answer_with_wrong_status_id = null;
      return $scope.states.answer_with_right_status_id = null;
    };
    set_correct_grammar_answer = function() {
      clear_grammar_answer_statuses();
      $scope.states.chosen_answer_id = $scope.current_point.question.right_answer_id;
      return $scope.states.answer_with_right_status_id = $scope.current_point.question.right_answer_id;
    };
    right_answer_exist = function() {
      var answer, right_answer;
      right_answer = ((function() {
        var i, len, ref, results;
        ref = $scope.current_point.question.answers;
        results = [];
        for (i = 0, len = ref.length; i < len; i++) {
          answer = ref[i];
          if (answer.id === $scope.current_point.question.right_answer_id) {
            results.push(answer);
          }
        }
        return results;
      })())[0];
      if (right_answer != null) {
        return true;
      } else {
        serverLogger.log("No right answer exist for point #" + $scope.current_point.id);
        return false;
      }
    };
    shake_review_pane = function() {
      return $scope.review.shake_pane = true;
    };
    play_sound = function() {
      return soundHandler.play(current_point(), $scope.states.current_phase !== 'spelling');
    };
    change_phase = function() {
      $scope.states.current_phase = next_phase();
      if (is_current_phase_first_phase()) {
        return finish_review();
      }
    };
    next_phase = function() {
      if ($scope.phases[$scope.phases.indexOf($scope.states.current_phase) + 1] != null) {
        return $scope.phases[$scope.phases.indexOf($scope.states.current_phase) + 1];
      } else {
        return $scope.phases[0];
      }
    };
    is_current_phase_first_phase = function() {
      return $scope.states.current_phase === $scope.phases[0];
    };
    $scope.enable_window_keyup = function() {
      return $scope.window_keyup_enabled = true;
    };
    $scope.disable_window_keyup = function() {
      return $scope.window_keyup_enabled = false;
    };
    $scope.remind_point = function() {
      if ($scope.states.current_phase === 'spelling' || $scope.states.current_phase === 'speaking') {
        $scope.states.show_reminding = true;
      } else if ($scope.states.current_phase === 'grammar') {
        set_correct_grammar_answer();
      } else if ($scope.states.current_phase === 'translating') {
        $scope.states.show_reminding = true;
        $scope.states.example_alternatives = [$scope.current_point.main_example.content];
      }
      reviewTracker.record_reminding();
      if ($scope.states.current_phase !== 'grammar' && $scope.states.current_phase !== 'translating') {
        return play_sound();
      }
    };
    register_sounds = function() {
      if (no_points()) {
        return;
      }
      return soundHandler.register(reviewTracker.points);
    };
    no_points = function() {
      return reviewTracker.points.length === 0;
    };
    display_point = function(point) {
      $scope.states.chosen_answer_id = null;
      $scope.states.current_point_id = point.id;
      return $scope.current_point = point;
    };
    store_review_data = function() {
      return reviewDataStorer.store($scope.states, reviewTracker.data());
    };
    restore_review_data = function() {
      var need_refresh, stored_data, stored_phases;
      stored_data = reviewDataStorer.restore();
      stored_phases = phases[stored_data.states.mode];
      need_refresh = (stored_phases == null) || stored_phases.indexOf(stored_data.states.current_phase) === -1;
      if (!need_refresh) {
        return httpApi.post('/user_points/load_reviewing_points', {
          point_ids: stored_data.review_data.point_ids
        }).then(function(response) {
          $scope.states = stored_data.states;
          $scope.phases = phases[$scope.states.mode];
          $scope.level_data = {
            around_levels: response.data.around_levels,
            current_score: response.data.score
          };
          $scope.total_points = response.data.total_points;
          $scope.due_points = response.data.due_points;
          stored_data.review_data.points = response.data.points;
          init_review(stored_data.review_data, false);
          return $scope.current_point = reviewTracker.current_point();
        }, function(response) {
          return load_review_data_from_server();
        });
      } else {
        return load_review_data_from_server();
      }
    };
    review_data_available_in_local_storage = function() {
      return reviewDataStorer.review_data_available();
    };
    detect_if_reviewing_points_are_submited_somewhere_else = function() {
      return httpApi.post('/user_points/today_reviewed_points_exist', {
        point_ids: reviewTracker.data().point_ids
      }).then(function(response) {
        if (response.data.exist) {
          reviewDataStorer.clear();
          return $scope.logout();
        }
      });
    };
    return $timeout(function() {
      return init_page();
    });
  }
]);

app.controller('TestCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $http, $timeout, invalidPointDetector;
    $http = $injector.get('$http');
    $timeout = $injector.get('$timeout');
    invalidPointDetector = $injector.get('invalidPointDetector');
    $scope.show_loader = function() {
      return $scope.loader_shown = true;
    };
    $scope.hide_loader = function() {
      return $scope.loader_shown = false;
    };
    $scope.throw_error = function() {
      throw new Error("An Error");
    };
    $scope.detect_invalid_point = (function(_this) {
      return function() {
        return invalidPointDetector.detect({});
      };
    })(this);
    $scope.fire_an_ajax_request = function() {
      $scope.firing_request = true;
      return $http.get('/invalid_url').then(function(response) {
        return console.log(response);
      }, function(error) {
        return console.log(error);
      })["finally"](function() {
        return $scope.firing_request = false;
      });
    };
    $scope.doRefresh = function() {
      console.log('refreshing...');
      return $timeout((function() {
        return $scope.$broadcast('scroll.refreshComplete');
      }), 2000);
    };
    $scope.source = "I am a docmor.";
    $scope.dest = "I'm a doctor";
    return $scope.dests = ['I love your', 'I lova your'];
  }
]);

app.config([
  '$provide', function($provide) {
    return $provide.decorator('$exceptionHandler', [
      '$delegate', '$injector', function($delegate, $injector) {
        return function(exception, cause) {
          var message, serverLogger;
          serverLogger = serverLogger || $injector.get('serverLogger');
          message = exception.message;
          if (cause != null) {
            message += ' (CAUSED BY: "' + cause + '")';
          }
          serverLogger.log_error(message);
          return $delegate(exception, cause);
        };
      }
    ]);
  }
]);


/*
 angular-diff-match-patch
 http://amweiss.github.io/angular-diff-match-patch/
 @license: MIT
 */

/* global DIFF_INSERT, DIFF_DELETE, DIFF_EQUAL, diff_match_patch */
angular.module('diff-match-patch', []).factory('dmp', function() {
  var assertArgumentsIsStrings, charsToWords, createHtmlFromDiffs, createHtmlLines, diffAttrName, diffClass, diffSymbol, diffTag, displayType, getHtmlPrefix, getHtmlSuffix, getTagAttrs, isEmptyObject, wordsToChars;
  displayType = {
    INSDEL: 0,
    LINEDIFF: 1
  };
  diffClass = function(op) {
    switch (op) {
      case DIFF_INSERT:
        return 'ins';
      case DIFF_DELETE:
        return 'del';
      case DIFF_EQUAL:
        return 'match';
    }
  };
  diffSymbol = function(op) {
    switch (op) {
      case DIFF_EQUAL:
        return ' ';
      case DIFF_INSERT:
        return '+';
      case DIFF_DELETE:
        return '-';
    }
  };
  diffTag = function(op) {
    switch (op) {
      case DIFF_EQUAL:
        return 'span';
      case DIFF_INSERT:
        return 'ins';
      case DIFF_DELETE:
        return 'del';
    }
  };
  diffAttrName = function(op) {
    switch (op) {
      case DIFF_EQUAL:
        return 'equal';
      case DIFF_INSERT:
        return 'insert';
      case DIFF_DELETE:
        return 'delete';
    }
  };
  isEmptyObject = function(o) {
    return Object.getOwnPropertyNames(o).length === 0;
  };
  getTagAttrs = function(options, op, attrs) {
    var k;
    var k, lis, tagOptions;
    attrs = attrs || {};
    tagOptions = {};
    if (angular.isDefined(options) && angular.isDefined(options.attrs)) {
      tagOptions = angular.copy(options.attrs[diffAttrName(op)] || {});
    }
    if (isEmptyObject(tagOptions) && isEmptyObject(attrs)) {
      return '';
    }
    for (k in attrs) {
      if (angular.isDefined(tagOptions[k])) {
        tagOptions[k] = attrs[k] + ' ' + tagOptions[k];
      } else {
        tagOptions[k] = attrs[k];
      }
    }
    lis = [];
    for (k in tagOptions) {
      lis.push(k + '="' + tagOptions[k] + '"');
    }
    return ' ' + lis.join(' ');
  };
  getHtmlPrefix = function(op, display, options) {
    var retVal, tag;
    retVal = '';
    switch (display) {
      case displayType.LINEDIFF:
        retVal = '<div class="' + diffClass(op) + '"><span' + getTagAttrs(options, op, {
          'class': 'noselect'
        }) + '>' + diffSymbol(op) + '</span>';
        break;
      case displayType.INSDEL:
        tag = diffTag(op);
        retVal = '<' + tag + getTagAttrs(options, op) + '>';
    }
    return retVal;
  };
  getHtmlSuffix = function(op, display) {
    var retVal;
    retVal = '';
    switch (display) {
      case displayType.LINEDIFF:
        retVal = '</div>';
        break;
      case displayType.INSDEL:
        retVal = '</' + diffTag(op) + '>';
    }
    return retVal;
  };

  /**
   * Split two texts into an array of words.  Reduce the texts to a string of
   * hashes where each Unicode character represents one line.
   * @param {string} text1 First string.
   * @param {string} text2 Second string.
   * @return {{chars1: string, chars2: string, wordArray: !Array.<string>}}
   *     An object containing the encoded text1, the encoded text2 and
   *     the array of unique words.
   *     The zeroth element of the array of unique words is intentionally blank.
   * @private
   */
  wordsToChars = function(text1, text2) {
    var chars1, chars2, wordArray, wordHash, wordsToCharsMunge;
    wordArray = [];
    wordHash = {};
    wordArray[0] = '\x00';

    /**
     * Split a text into an array of words.  Reduce the texts to a string of
     * hashes where each Unicode character represents one word.
     * Modifies wordarray and wordhash through being a closure.
     * @param {string} text String to encode.
     * @return {string} Encoded string.
     * @private
     */
    wordsToCharsMunge = function(text) {
      var chars, word, wordArrayLength, wordEnd, wordStart;
      text = text.replace(/\s/, ' ');
      chars = '';
      wordStart = 0;
      wordEnd = -1;
      wordArrayLength = wordArray.length;
      while (wordEnd < text.length - 1) {
        wordEnd = text.indexOf(' ', wordStart);
        if (wordEnd === -1) {
          wordEnd = text.length - 1;
        }
        word = text.substring(wordStart, wordEnd + 1);
        wordStart = wordEnd + 1;
        if ((wordHash.hasOwnProperty ? wordHash.hasOwnProperty(word) : wordHash[word] !== void 0)) {
          chars += String.fromCharCode(wordHash[word]);
        } else {
          chars += String.fromCharCode(wordArrayLength);
          wordHash[word] = wordArrayLength;
          wordArray[wordArrayLength++] = word;
        }
      }
      return chars;
    };
    chars1 = wordsToCharsMunge(text1);
    chars2 = wordsToCharsMunge(text2);
    return {
      chars1: chars1,
      chars2: chars2,
      wordArray: wordArray
    };
  };

  /**
   * Rehydrate the text in a diff from a string of word hashes to real text.
   * 
   * @param {!Array.<!diff_match_patch.Diff>} diffs Array of diff tuples.
   * @param {!Array.<string>} wordArray Array of unique words.
   * @private
   */
  charsToWords = function(diffs, wordArray) {
    var chars, results, text, x, y;
    x = 0;
    results = [];
    while (x < diffs.length) {
      chars = diffs[x][1];
      text = [];
      y = 0;
      while (y < chars.length) {
        text[y] = wordArray[chars.charCodeAt(y)];
        y++;
      }
      diffs[x][1] = text.join('');
      results.push(x++);
    }
    return results;
  };
  createHtmlLines = function(text, op, options) {
    var lines, y;
    lines = text.split('\n');
    y = 0;
    while (y < lines.length) {
      if (lines[y].length === 0) {
        y++;
        continue;
      }
      lines[y] = getHtmlPrefix(op, displayType.LINEDIFF, options) + lines[y] + getHtmlSuffix(op, displayType.LINEDIFF);
      y++;
    }
    return lines.join('');
  };
  createHtmlFromDiffs = function(diffs, display, options) {
    var data, html, op, pattern_amp, pattern_gt, pattern_lt, text, x;
    pattern_amp = /&/g;
    pattern_lt = /</g;
    pattern_gt = />/g;
    text = '';
    x = 0;
    while (x < diffs.length) {
      data = diffs[x][1];
      text = data.replace(pattern_amp, '&amp;').replace(pattern_lt, '&lt;').replace(pattern_gt, '&gt;');
      diffs[x][1] = text;
      x++;
    }
    html = [];
    x = 0;
    while (x < diffs.length) {
      op = diffs[x][0];
      text = diffs[x][1];
      if (display === displayType.LINEDIFF) {
        html[x] = createHtmlLines(text, op, options);
      } else {
        html[x] = getHtmlPrefix(op, display, options) + text + getHtmlSuffix(op, display);
      }
      x++;
    }
    return html.join('');
  };
  assertArgumentsIsStrings = function(left, right) {
    return angular.isString(left) && angular.isString(right);
  };
  return {
    createDiffHtml: function(left, right, options) {
      var diffs, dmp;
      if (assertArgumentsIsStrings(left, right)) {
        dmp = new diff_match_patch;
        diffs = dmp.diff_main(left, right);
        return createHtmlFromDiffs(diffs, displayType.INSDEL, options);
      } else {
        return '';
      }
    },
    createProcessingDiffHtml: function(left, right, options) {
      var diffs, dmp;
      if (assertArgumentsIsStrings(left, right)) {
        dmp = new diff_match_patch;
        diffs = dmp.diff_main(left, right);
        dmp.diff_cleanupEfficiency(diffs);
        return createHtmlFromDiffs(diffs, displayType.INSDEL, options);
      } else {
        return '';
      }
    },
    createSemanticDiffHtml: function(left, right, options) {
      var diffs, dmp;
      if (assertArgumentsIsStrings(left, right)) {
        dmp = new diff_match_patch;
        diffs = dmp.diff_main(left, right);
        dmp.diff_cleanupSemantic(diffs);
        return createHtmlFromDiffs(diffs, displayType.INSDEL, options);
      } else {
        return '';
      }
    },
    createWordDiffHtml: function(left, right, options) {
      var a, diffs, dmp, text1, text2, wordarray;
      if (assertArgumentsIsStrings(left, right)) {
        dmp = new diff_match_patch;
        a = wordsToChars(left, right);
        text1 = a.chars1;
        text2 = a.chars2;
        wordarray = a.wordArray;
        diffs = dmp.diff_main(text1, text2);
        charsToWords(diffs, wordarray);
        return createHtmlFromDiffs(diffs, displayType.INSDEL, options);
      } else {
        return '';
      }
    },
    findNearestDiff: function(source, dests, prioritizedDest) {
      var dest, diffLengths, i, len, minLength;
      diffLengths = (function() {
        var i, len, results;
        results = [];
        for (i = 0, len = dests.length; i < len; i++) {
          dest = dests[i];
          results.push(this._diffLength(source, dest));
        }
        return results;
      }).call(this);
      minLength = Math.min.apply(this, diffLengths);
      if ((prioritizedDest != null) && this._diffLength(source, prioritizedDest) === minLength) {
        return prioritizedDest;
      }
      for (i = 0, len = dests.length; i < len; i++) {
        dest = dests[i];
        if (this._diffLength(source, dest) === minLength) {
          return dest;
        }
      }
    },
    _diffLength: function(source, dest) {
      return new diff_match_patch().diff_main(source, dest).length;
    },
    _array_unique: function(arr) {
      var i, item, len, result;
      result = [];
      for (i = 0, len = arr.length; i < len; i++) {
        item = arr[i];
        if (result.indexOf(item) === -1) {
          result.push(item);
        }
      }
      return result;
    }
  };
}).directive('diff', [
  '$compile', 'dmp', function($compile, dmp) {
    var ddo;
    ddo = {
      scope: {
        left: '=leftObj',
        right: '=rightObj',
        options: '=options'
      },
      link: function(scope, iElement) {
        var listener;
        listener = function() {
          iElement.html(dmp.createDiffHtml(scope.left, scope.right, scope.options));
          return $compile(iElement.contents())(scope);
        };
        scope.$watch('left', listener);
        return scope.$watch('right', listener);
      }
    };
    return ddo;
  }
]).directive('processingDiff', [
  '$compile', 'dmp', function($compile, dmp) {
    var ddo;
    ddo = {
      scope: {
        left: '=leftObj',
        right: '=rightObj',
        options: '=options'
      },
      link: function(scope, iElement) {
        var listener;
        listener = function() {
          iElement.html(dmp.createProcessingDiffHtml(scope.left, scope.right, scope.options));
          return $compile(iElement.contents())(scope);
        };
        scope.$watch('left', listener);
        return scope.$watch('right', listener);
      }
    };
    return ddo;
  }
]).directive('semanticDiff', [
  '$compile', 'dmp', function($compile, dmp) {
    var ddo;
    ddo = {
      scope: {
        left: '=leftObj',
        right: '=rightObj',
        options: '=options'
      },
      link: function(scope, iElement) {
        var listener;
        listener = function() {
          iElement.html(dmp.createSemanticDiffHtml(scope.left, scope.right, scope.options));
          return $compile(iElement.contents())(scope);
        };
        scope.$watch('left', listener);
        return scope.$watch('right', listener);
      }
    };
    return ddo;
  }
]).directive('wordDiffMany', [
  '$compile', 'dmp', function($compile, dmp) {
    return {
      scope: {
        left: '=leftObj',
        right: '=rightObjs',
        options: '=options'
      },
      link: function(scope, iElement) {
        var listener;
        listener = function() {
          var dests, nearestDest;
          dests = scope.right || [];
          nearestDest = dmp.findNearestDiff(scope.left, dests);
          iElement.html(dmp.createWordDiffHtml(scope.left + ' ', nearestDest + ' ', scope.options));
          return $compile(iElement.contents())(scope);
        };
        scope.$watch('left', listener);
        return scope.$watch('right', listener);
      }
    };
  }
]);

app.directive('dynamic', [
  '$compile', function($compile) {
    return {
      restrict: 'A',
      replace: true,
      link: function(scope, element, attrs) {
        return scope.$watch(attrs.dynamic, function(html) {
          element.html(html);
          return $compile(element.contents())(scope);
        });
      }
    };
  }
]);

app.directive('svSrc', [
  'Constants', '$timeout', function(Constants, $timeout) {
    return {
      restrict: 'A',
      scope: {
        svSrc: '@'
      },
      link: function(scope, element, attrs) {
        var loadImage;
        loadImage = function() {
          var img, img_src;
          if ((scope.svSrc != null) && scope.svSrc !== "") {
            img_src = Constants.asset_host + scope.svSrc;
            element.hide();
            img = new Image();
            img.src = img_src;
            return img.onload = function() {
              element.attr('src', img_src).show();
              return img = null;
            };
          }
        };
        return scope.$watch('svSrc', function() {
          return loadImage();
        });
      }
    };
  }
]);

app.service('HttpResponseErrorInterceptor', [
  '$injector', function($injector) {
    var $q;
    $q = $injector.get('$q');
    return {
      responseError: function(error) {
        var message, serverLogger;
        if (error.status !== 401 && !error.config.ignore_response_error_interceptor) {
          serverLogger = $injector.get('serverLogger');
          message = "Http Error: ";
          message += " | Status Code: " + error.status;
          message += " | status Text : " + error.statusText;
          serverLogger.log(message);
        }
        return $q.reject(error);
      }
    };
  }
]).config([
  '$httpProvider', function($httpProvider) {
    return $httpProvider.interceptors.push('HttpResponseErrorInterceptor');
  }
]);


/**! 
 * @license angular-flash v0.1.14
 * Copyright (c) 2013 William L. Bunselmeyer. https://github.com/wmluke/angular-flash
 * License: MIT
 */

/* global angular */
(function() {
  'use strict';
  var Flash, dismissSubscriberCount, subscriberCount;
  subscriberCount = 0;
  dismissSubscriberCount = 0;
  Flash = function(options) {
    var _error, _error_next, _info, _info_next, _next, _notify, _options, _self, _success, _success_next, _type, _warn, _warn_next;
    _options = angular.extend({
      id: null,
      subscribers: {},
      dismissSubscribers: {},
      classnames: {
        error: [],
        warn: [],
        info: [],
        success: []
      }
    }, options);
    _self = this;
    _success = void 0;
    _success_next = void 0;
    _info = void 0;
    _info_next = void 0;
    _warn = void 0;
    _warn_next = void 0;
    _error = void 0;
    _error_next = void 0;
    _type = void 0;
    _next = false;
    _notify = function(type, message) {
      angular.forEach(_options.subscribers, function(subscriber) {
        var matchesId, matchesType;
        matchesType = !subscriber.type || subscriber.type === type;
        matchesId = !_options.id && !subscriber.id || subscriber.id === _options.id;
        if (matchesType && matchesId) {
          subscriber.cb(message, type);
        }
      });
    };
    this.clean = function() {
      _success = null;
      _info = null;
      _warn = null;
      _error = null;
      _type = null;
    };
    this.apply_nexts = function() {
      if (_success_next !== null) {
        _self.success = _success_next;
        _success_next = null;
      }
      if (_info_next !== null) {
        _self.info = _info_next;
        _info_next = null;
      }
      if (_warn_next !== null) {
        _self.warn = _warn_next;
        _warn_next = null;
      }
      if (_error_next !== null) {
        _self.error = _error_next;
        _error_next = null;
      }
    };
    this.subscribe_dismiss = function(subscriber, id) {
      dismissSubscriberCount += 1;
      _options.dismissSubscribers[dismissSubscriberCount] = {
        cb: subscriber,
        id: id
      };
      return dismissSubscriberCount;
    };
    this.unsubscribe_dismiss = function(handle) {
      delete _options.dismissSubscribers[handle];
    };
    this.subscribe = function(subscriber, type, id) {
      subscriberCount += 1;
      _options.subscribers[subscriberCount] = {
        cb: subscriber,
        type: type,
        id: id
      };
      return subscriberCount;
    };
    this.unsubscribe = function(handle) {
      delete _options.subscribers[handle];
    };
    this.to = function(id) {
      var options;
      options = angular.copy(_options);
      options.id = id;
      return new Flash(options);
    };
    this.dismiss = function(id) {
      angular.forEach(_options.dismissSubscribers, function(subscriber) {
        var matchesId;
        matchesId = !_options.id && !subscriber.id || subscriber.id === _options.id || id === ':all';
        if (matchesId) {
          subscriber.cb();
        }
      });
    };
    Object.defineProperty(this, 'next', {
      get: function() {
        _next = true;
        return _self;
      }
    });
    Object.defineProperty(this, 'success', {
      get: function() {
        return _success;
      },
      set: function(message) {
        if (_next) {
          _success_next = message;
          _next = false;
        } else {
          _success = message;
          _type = 'success';
          _notify(_type, message);
        }
      }
    });
    Object.defineProperty(this, 'info', {
      get: function() {
        return _info;
      },
      set: function(message) {
        if (_next) {
          _info_next = message;
          _next = false;
        } else {
          _info = message;
          _type = 'info';
          _notify(_type, message);
        }
      }
    });
    Object.defineProperty(this, 'warn', {
      get: function() {
        return _warn;
      },
      set: function(message) {
        if (_next) {
          _warn_next = message;
          _next = false;
        } else {
          _warn = message;
          _type = 'warn';
          _notify(_type, message);
        }
      }
    });
    Object.defineProperty(this, 'error', {
      get: function() {
        return _error;
      },
      set: function(message) {
        if (_next) {
          _error_next = message;
          _next = false;
        } else {
          _error = message;
          _type = 'error';
          _notify(_type, message);
        }
      }
    });
    Object.defineProperty(this, 'type', {
      get: function() {
        return _type;
      }
    });
    Object.defineProperty(this, 'message', {
      get: function() {
        if (_type) {
          return _self[_type];
        } else {
          return null;
        }
      }
    });
    Object.defineProperty(this, 'classnames', {
      get: function() {
        return _options.classnames;
      }
    });
    Object.defineProperty(this, 'id', {
      get: function() {
        return _options.id;
      }
    });
  };
  angular.module('angular-flash.service', []).provider('flash', function() {
    var _self;
    _self = this;
    this.errorClassnames = ['alert-danger'];
    this.warnClassnames = ['alert-warn'];
    this.infoClassnames = ['alert-info'];
    this.successClassnames = ['alert-success'];
    this.$get = function() {
      return new Flash({
        classnames: {
          error: _self.errorClassnames,
          warn: _self.warnClassnames,
          info: _self.infoClassnames,
          success: _self.successClassnames
        }
      });
    };
  }).run([
    '$rootScope', 'flash', function($rootScope, flash) {
      $rootScope.$on('$stateChangeSuccess', function() {
        flash.error = '';
        flash.success = '';
        flash.info = '';
        flash.dismiss(':all');
        flash.apply_nexts();
      });
    }
  ]);
})();


/* global angular */

(function() {
  var flashAlertDirective, isBlank;
  isBlank = function(str) {
    if (str === null || str === void 0) {
      str = '';
    }
    return /^\s*$/.test(str);
  };
  flashAlertDirective = function(flash, $timeout) {
    return {
      scope: true,
      link: function($scope, element, attr) {
        var dismissSubscribeHandle, removeAlertClasses, show, subscribeHandle, timeoutHandle;
        $scope.alert_shown = false;
        timeoutHandle = void 0;
        subscribeHandle = void 0;
        dismissSubscribeHandle = void 0;
        removeAlertClasses = function() {
          var classnames;
          classnames = [].concat(flash.classnames.error, flash.classnames.warn, flash.classnames.info, flash.classnames.success);
          return angular.forEach(classnames, function(clazz) {
            return element.removeClass(clazz);
          });
        };
        show = function(message, type) {
          var delay;
          if (timeoutHandle) {
            $timeout.cancel(timeoutHandle);
          }
          $scope.flash.type = type;
          $scope.flash.message = message;
          removeAlertClasses();
          angular.forEach(flash.classnames[type], function(clazz) {
            return element.addClass(clazz);
          });
          if (!isBlank(attr.activeClass)) {
            element.addClass(attr.activeClass);
          }
          delay = Number(attr.duration || 5000);
          if (delay > 0) {
            timeoutHandle = $timeout($scope.hide, delay);
          }
          return $scope.alert_shown = true;
        };
        $scope.flash = {};
        $scope.hide = function() {
          removeAlertClasses();
          return $scope.alert_shown = false;
        };
        $scope.$watch('alert_shown', function(value) {
          if (!isBlank(attr.activeClass)) {
            return element.toggleClass(attr.activeClass, value);
          }
        });
        $scope.$on('$destroy', function() {
          flash.clean();
          flash.unsubscribe(subscribeHandle);
          return flash.unsubscribe_dismiss(dismissSubscribeHandle);
        });
        subscribeHandle = flash.subscribe(show, attr.flashAlert, attr.id);
        dismissSubscribeHandle = flash.subscribe_dismiss($scope.hide, attr.id);

        /**
         * Fixes timing issues: display the last flash message sent before this directive subscribed.
         */
        if (attr.flashAlert && flash[attr.flashAlert]) {
          show(flash[attr.flashAlert], attr.flashAlert);
        }
        if (!attr.flashAlert && flash.message) {
          return show(flash.message, flash.type);
        }
      }
    };
  };
  'use strict';
  return angular.module('angular-flash.flash-alert-directive', ['angular-flash.service']).directive('flashAlert', ['flash', '$timeout', flashAlertDirective]);
})();

app.factory('date', [
  function() {
    return {
      current_timestamp: function() {
        return Date.now();
      },
      add_days: function(timestamp, days) {
        return new Date(timestamp + days * 24 * 60 * 60 * 1000).getTime();
      }
    };
  }
]);

app.factory('gateKeeper', [
  '$injector', function($injector) {
    var $q, $rootScope, $state, $timeout, Auth, GateKeeper;
    $q = $injector.get('$q');
    $timeout = $injector.get('$timeout');
    $state = $injector.get('$state');
    Auth = $injector.get('Auth');
    $rootScope = $injector.get('$rootScope');
    GateKeeper = (function() {
      function GateKeeper() {}

      GateKeeper.prototype.check = function() {
        var deferred;
        deferred = $q.defer();
        Auth.currentUser().then(function(user) {
          $rootScope.currentUser = user;
          return deferred.resolve();
        }, function() {
          $timeout(function() {
            return $state.go('anonymous.login');
          });
          return deferred.reject;
        });
        return deferred.promise;
      };

      return GateKeeper;

    })();
    return new GateKeeper();
  }
]);

app.factory("httpApi", [
  '$http', 'Constants', function($http, Constants) {
    var api_url, httpApi, remove_slashes_at_the_beginning;
    httpApi = function(config) {
      config.url = api_url(config.url);
      return $http(config);
    };
    httpApi.get = function(url, config) {
      return $http.get(api_url(url), config);
    };
    httpApi.post = function(url, data, config) {
      return $http.post(api_url(url), data, config);
    };
    httpApi.put = function(url, data, config) {
      return $http.put(api_url(url), data, config);
    };
    httpApi["delete"] = function(url, config) {
      return $http["delete"](api_url(url), config);
    };
    remove_slashes_at_the_beginning = function(url) {
      return url.replace(/^(\s)*(\/)*/, '');
    };
    api_url = function(url) {
      return Constants.api_endpoint + remove_slashes_at_the_beginning(url);
    };
    return httpApi;
  }
]);

app.factory('invalidPointDetector', [
  'serverLogger', function(serverLogger) {
    var InvalidPointDetector;
    InvalidPointDetector = (function() {
      function InvalidPointDetector() {}

      InvalidPointDetector.prototype.detect = function(point) {
        var message;
        message = "";
        if (point == null) {
          message += "Current point is undefined or null";
        } else {
          if (point.sound == null) {
            message += " no sound.";
          }
          if (point.main_example == null) {
            message += " no main example.";
          } else if (point.main_example.sound == null) {
            message += " main example has no sound";
          }
          if (point.question == null) {
            message += " no question.";
          } else {
            if (point.question.answers.length <= 1) {
              message += " question has less than two answers.";
            }
            if (point.question.right_answer_id == null) {
              message += " question has no specified answer";
            }
          }
        }
        if (message !== "") {
          message = "Invalid point {id: " + (point != null ? point.id : void 0) + ", content: " + (point != null ? point.content : void 0) + "}." + message;
          return serverLogger.log(message);
        }
      };

      return InvalidPointDetector;

    })();
    return new InvalidPointDetector();
  }
]);

app.factory('platform', [
  '$injector', function($injector) {
    var PlatForm;
    PlatForm = (function() {
      function PlatForm() {}

      PlatForm.prototype.is_mobile_app = function() {
        return $injector.has('$ionicPlatform');
      };

      PlatForm.prototype.is_web_app = function() {
        return !this.is_mobile_app();
      };

      return PlatForm;

    })();
    return new PlatForm();
  }
]);

app.factory('reviewDataStorer', [
  '$injector', function($injector) {
    var $filter, $rootScope, ReviewDataStorer, localStorageService, serverLogger;
    $filter = $injector.get('$filter');
    $rootScope = $injector.get('$rootScope');
    serverLogger = $injector.get('serverLogger');
    localStorageService = $injector.get('localStorageService');
    if (!localStorageService.isSupported) {
      serverLogger.log("Local Storage is not supported");
    }
    ReviewDataStorer = (function() {
      function ReviewDataStorer() {}

      ReviewDataStorer.prototype.store = function(states, data) {
        if (this.local_storage_supported()) {
          return localStorageService.set(this.storage_key(), {
            valid_date: this.format_date(new Date()),
            states: states,
            review_data: data
          });
        }
      };

      ReviewDataStorer.prototype.restore = function() {
        if (this.local_storage_supported()) {
          return localStorageService.get(this.storage_key());
        }
      };

      ReviewDataStorer.prototype.review_data_available = function() {
        var ref, stored_data;
        if (this.local_storage_supported()) {
          stored_data = localStorageService.get(this.storage_key());
          return ((stored_data != null ? stored_data.valid_date : void 0) != null) && stored_data.valid_date === this.format_date(new Date()) && ((ref = stored_data.review_data.point_ids) != null ? ref.length : void 0) > 0;
        } else {
          return false;
        }
      };

      ReviewDataStorer.prototype.clear = function() {
        return localStorageService.remove(this.storage_key(), null);
      };

      ReviewDataStorer.prototype.local_storage_supported = function() {
        return localStorageService.isSupported;
      };

      ReviewDataStorer.prototype.storage_key = function() {
        return 'review_data_of_user_' + $rootScope.currentUser.id;
      };

      ReviewDataStorer.prototype.format_date = function(date) {
        return $filter('date')(date, 'MM/dd/yyyy');
      };

      return ReviewDataStorer;

    })();
    return new ReviewDataStorer();
  }
]);

app.factory('reviewInactivityDetector', [
  '$injector', function($injector) {
    var $interval, ReviewInactivityDetector, date;
    $interval = $injector.get('$interval');
    date = $injector.get('date');
    ReviewInactivityDetector = (function() {
      function ReviewInactivityDetector() {}

      ReviewInactivityDetector.prototype.last_active_at = date.current_timestamp();

      ReviewInactivityDetector.prototype.interval = null;

      ReviewInactivityDetector.prototype.callback = null;

      ReviewInactivityDetector.prototype.start = function(callback) {
        this.callback = callback;
        if (typeof interval === "undefined" || interval === null) {
          return this.interval = $interval((function(_this) {
            return function() {
              return _this.detect_inactivity();
            };
          })(this), 1000);
        }
      };

      ReviewInactivityDetector.prototype.track_last_activitiy = function() {
        return this.last_active_at = date.current_timestamp();
      };

      ReviewInactivityDetector.prototype.detect_inactivity = function() {
        if (date.current_timestamp() - this.last_active_at > 120 * 1000) {
          this.last_active_at = date.current_timestamp();
          if (this.callback != null) {
            return this.callback();
          }
        }
      };

      ReviewInactivityDetector.prototype.stop = function() {
        $interval.cancel(this.interval);
        this.interval = null;
        return this.callback = null;
      };

      return ReviewInactivityDetector;

    })();
    return new ReviewInactivityDetector();
  }
]);

'use strict';
var indexOf = [].indexOf || function(item) { for (var i = 0, l = this.length; i < l; i++) { if (i in this && this[i] === item) return i; } return -1; };

app.factory('reviewTracker', function() {
  var ReviewTracker;
  ReviewTracker = (function() {
    function ReviewTracker() {
      this.reset({
        points: []
      });
    }

    ReviewTracker.prototype.reset = function(data, end_turn) {
      this.points = data.points;
      this.turn = data.turn || 1;
      this.big_turn = data.big_turn || 1;
      this.reminded_points = data.reminded_points || {};
      this.point_id = data.point_id || (this.points[0] != null ? this.points[0].id : null);
      return this.end_turn = end_turn || null;
    };

    ReviewTracker.prototype.data = function() {
      var point, point_ids;
      point_ids = (function() {
        var j, len, ref, results;
        ref = this.points;
        results = [];
        for (j = 0, len = ref.length; j < len; j++) {
          point = ref[j];
          results.push(point.id);
        }
        return results;
      }).call(this);
      return {
        point_ids: point_ids,
        turn: this.turn,
        big_turn: this.big_turn,
        reminded_points: this.reminded_points,
        point_id: this.point_id
      };
    };

    ReviewTracker.prototype.current_point = function() {
      var point;
      return ((function() {
        var j, len, ref, results;
        ref = this.points;
        results = [];
        for (j = 0, len = ref.length; j < len; j++) {
          point = ref[j];
          if (point.id === this.point_id) {
            results.push(point);
          }
        }
        return results;
      }).call(this))[0];
    };

    ReviewTracker.prototype.next_point = function() {
      var previous_big_turn, previous_point;
      previous_point = this.current_point();
      previous_big_turn = this.big_turn;
      this._next();
      if (this.current_point().id === previous_point.id && this.big_turn === previous_big_turn) {
        this._next();
      }
      return this.current_point();
    };

    ReviewTracker.prototype.previous_point = function() {
      this._previous();
      return this.current_point();
    };

    ReviewTracker.prototype.current_index = function() {
      return this._current_index();
    };

    ReviewTracker.prototype.record_reminding = function() {
      var point_id;
      point_id = this._current();
      if (!(this.turn.toString() in this.reminded_points)) {
        this.reminded_points[this.turn.toString()] = [];
      }
      if (indexOf.call(this.reminded_points[this.turn.toString()], point_id) < 0) {
        return this.reminded_points[this.turn.toString()].push(point_id);
      }
    };

    ReviewTracker.prototype.active_ids = function() {
      var active_ids, point;
      active_ids = this.reminded_points[(this.turn - 1).toString()];
      if (active_ids == null) {
        active_ids = (function() {
          var j, len, ref, results;
          ref = this.points;
          results = [];
          for (j = 0, len = ref.length; j < len; j++) {
            point = ref[j];
            results.push(point.id);
          }
          return results;
        }).call(this);
      }
      return active_ids;
    };

    ReviewTracker.prototype.reminded_times = function() {
      var id, j, k, len, len1, point, point_ids, ref, ref1, reminded_times, turn;
      reminded_times = {};
      ref = this.reminded_points;
      for (turn in ref) {
        point_ids = ref[turn];
        for (j = 0, len = point_ids.length; j < len; j++) {
          id = point_ids[j];
          if (id in reminded_times) {
            reminded_times[id.toString()] += 1;
          } else {
            reminded_times[id] = 1;
          }
        }
      }
      ref1 = this.points;
      for (k = 0, len1 = ref1.length; k < len1; k++) {
        point = ref1[k];
        if (!(point.id in reminded_times)) {
          reminded_times[point.id] = 0;
        }
      }
      return reminded_times;
    };

    ReviewTracker.prototype.point_count = function() {
      return this.points.length;
    };

    ReviewTracker.prototype._next = function() {
      var i, index, j, ref, ref1, ref2, ref3;
      index = this._current_index() + 1;
      while (true) {
        for (i = j = ref = index, ref1 = this.points.length; ref <= ref1 ? j < ref1 : j > ref1; i = ref <= ref1 ? ++j : --j) {
          if (ref2 = this.points[i].id, indexOf.call(this.active_ids(), ref2) >= 0) {
            index = i;
            break;
          }
        }
        if (index < this.points.length && (ref3 = this.points[index].id, indexOf.call(this.active_ids(), ref3) >= 0)) {
          break;
        } else {
          if ((this.reminded_points[this.turn.toString()] == null) || this.reminded_points[this.turn.toString()].length === 0) {
            if (this.end_turn != null) {
              this.end_turn(this.big_turn);
            }
            this.big_turn += 1;
          }
          this.turn += 1;
          index = 0;
        }
      }
      this.point_id = this.points[index].id;
      return this._current();
    };

    ReviewTracker.prototype._previous = function() {
      var current_index, index, ref, ref1;
      index = current_index = this._current_index();
      while (index > 0) {
        index -= 1;
        if (ref = this.points[index].id, indexOf.call(this.active_ids(), ref) >= 0) {
          break;
        }
      }
      if (ref1 = this.points[index].id, indexOf.call(this.active_ids(), ref1) < 0) {
        index = current_index;
      }
      this.point_id = this.points[index].id;
      return this._current();
    };

    ReviewTracker.prototype._current = function() {
      return this.point_id;
    };

    ReviewTracker.prototype._current_index = function() {
      var index, point;
      return ((function() {
        var j, len, ref, results;
        ref = this.points;
        results = [];
        for (index = j = 0, len = ref.length; j < len; index = ++j) {
          point = ref[index];
          if (point.id === this.point_id) {
            results.push(index);
          }
        }
        return results;
      }).call(this))[0];
    };

    return ReviewTracker;

  })();
  return new ReviewTracker();
});

app.factory('serverLogger', [
  '$injector', function($injector) {
    var $location, ServerLogger, deviceDetector, httpApi;
    httpApi = $injector.get('httpApi');
    deviceDetector = $injector.get('deviceDetector');
    $location = $injector.get('$location');
    ServerLogger = (function() {
      function ServerLogger() {}

      ServerLogger.prototype.log = function(content) {
        var device_info;
        device_info = "URL: " + $location.url();
        device_info += " | Device: " + deviceDetector.device;
        device_info += " | OS: " + deviceDetector.os;
        device_info += " | OS Version: " + deviceDetector.os_version;
        device_info += " | Browser: " + deviceDetector.browser;
        device_info += " | Browser Version: " + deviceDetector.browser_version;
        httpApi.post("logs", {
          content: content,
          type: 'Javascript',
          device: device_info
        }, {
          ignore_response_error_interceptor: true
        });
        return typeof console !== "undefined" && console !== null ? console.log(content) : void 0;
      };

      ServerLogger.prototype.log_error = function(message) {
        return this.log(message);
      };

      return ServerLogger;

    })();
    return new ServerLogger();
  }
]);

app.factory('Uploader', [
  'Upload', 'Constants', function(Upload, Constants) {
    var Uploader;
    Uploader = (function() {
      function Uploader() {}

      Uploader.prototype.upload = function(config) {
        config.url = Constants.api_endpoint + config.url;
        this._strip_null_values(config.data);
        return Upload.upload(config);
      };

      Uploader.prototype._strip_null_values = function(object) {
        var key, results, value;
        results = [];
        for (key in object) {
          value = object[key];
          if (value === null) {
            results.push(delete object[key]);
          } else if (typeof value === "object") {
            results.push(this._strip_null_values(value));
          } else {
            results.push(void 0);
          }
        }
        return results;
      };

      return Uploader;

    })();
    return new Uploader();
  }
]);
