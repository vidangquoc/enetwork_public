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
                          'ng.deviceDetector',
                          'ngFileUpload',
                          'ngCordova',
                          'LocalStorageModule',
                          'diff-match-patch',
                          'ngMessages'
                        ]);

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
    
  });
});

app.constant("Constants", {
  api_version: '1000',
  domain: 'encake.com',
  android_sender_id: '613595444997',
  api_endpoint: 'http://localhost:3000/api/',
  asset_host: 'http://localhost:3000/'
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
    if ((ionic.Platform.grade == null) || ionic.Platform.grade.toLowerCase !== 'a') {
      return $ionicConfigProvider.views.transition('none');
    }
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

app.directive('shake', [
  '$animate', '$timeout', function($animate, $timeout) {
    return {
      restrict: 'A',
      scope: {
        shake: '='
      },
      link: function(scope, element, attrs) {
        return scope.$watch('shake', function(value) {
          if (value) {
            $animate.addClass(element, 'animated shake');
            return $timeout(function() {
              $animate.removeClass(element, 'animated shake');
              return scope.shake = false;
            }, 1000);
          }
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
              return httpApi.put(attrs.updateTeaserPath.replace('(action_id)', scope.data.action_id), {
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
      element.append($('<div>').addClass('mark').html('vi'));
      $tooltip_trigger = $('<div>').addClass('tooltip-trigger').attr('title', attrs.title).html('vi');
      element.append($tooltip_trigger);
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

      SoundHandler.prototype.registered_sounds = {};

      SoundHandler.prototype.playing_sound_key = null;

      SoundHandler.prototype.options = {};

      SoundHandler.prototype.setup = function(options) {
        if (options == null) {
          options = {};
        }
        return this.options = options;
      };

      SoundHandler.prototype.play_sound = function(sound, callback) {
        var key, ref, ref1;
        if (this._sound_registered(sound)) {
          key = this._sound_key(sound);
          if ((ref = this.sounds[this.playing_sound_key]) != null) {
            ref.stop();
          }
          if ((ref1 = this.sounds[key]) != null) {
            ref1.play();
          }
          this.playing_sound_key = key;
          if (callback != null) {
            return callback();
          }
        } else {
          return this.register_sound(sound, true, callback);
        }
      };

      SoundHandler.prototype.register_sound = function(sound, play, callback) {
        var file_name, file_path, file_version, key, url;
        if (play == null) {
          play = false;
        }
        if (callback == null) {
          callback = null;
        }
        if (this._sound_registered(sound)) {
          return;
        }
        key = this._sound_key(sound);
        this.registered_sounds[key] = true;
        file_version = Date.parse(sound.updated_at) / 1000;
        file_name = key + "_" + file_version + ".mp3";
        url = this.options.sound_path.replace('(sound_id)', sound.id).replace('(version)', file_version) + '.mp3';
        file_path = cordova.file.cacheDirectory + '/' + file_name;
        return this._check_file(cordova.file.cacheDirectory, file_name).then((function(_this) {
          return function() {
            _this.sounds[key] = new Media(file_path);
            if (play) {
              return _this.play_sound(sound, callback);
            }
          };
        })(this), (function(_this) {
          return function() {
            return $cordovaFileTransfer.download(url, file_path, {}, true).then(function() {
              _this.sounds[key] = new Media(file_path);
              if (play) {
                return _this.play_sound(sound, callback);
              }
            });
          };
        })(this));
      };

      SoundHandler.prototype.release_all_sounds = function(stop_playing_sound) {
        var key, results;
        if (stop_playing_sound == null) {
          stop_playing_sound = false;
        }
        this.registered_sounds = {};
        results = [];
        for (key in this.sounds) {
          results.push(this._check_sound_media_to_release(key, stop_playing_sound));
        }
        return results;
      };

      SoundHandler.prototype._check_sound_media_to_release = function(key, stop_playing_sound) {
        if (this.sounds[key] == null) {
          return;
        }
        return this.sounds[key].getCurrentPosition((function(_this) {
          return function(position) {
            if (position <= 0 || stop_playing_sound) {
              return _this._release_sound_media(key);
            } else {
              return $timeout(function() {
                return _this._check_sound_media_to_release(key, stop_playing_sound);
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
        var ref;
        if ((ref = this.sounds[key]) != null) {
          ref.release();
        }
        return delete this.sounds[key];
      };

      SoundHandler.prototype._sound_key = function(sound) {
        return sound.id;
      };

      SoundHandler.prototype._sound_registered = function(sound) {
        return (this.registered_sounds[this._sound_key(sound)] != null) && this.registered_sounds[this._sound_key(sound)];
      };

      SoundHandler.prototype._check_file = function(path, file) {
        var directory, err, q;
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
    var SoundHandler, serverLogger;
    serverLogger = $injector.get('serverLogger');
    SoundHandler = (function() {
      function SoundHandler() {}

      SoundHandler.prototype.playing_sound_key = null;

      SoundHandler.prototype.options = {};

      SoundHandler.prototype.registered_sounds = {};

      SoundHandler.prototype.sounds = {};

      SoundHandler.prototype.setup = function(options) {
        if (options == null) {
          options = {};
        }
        return this.options = options;
      };

      SoundHandler.prototype.play_sound = function(sound, callback) {
        var ref;
        if (callback == null) {
          callback = null;
        }
        if (this._sound_registered(sound)) {
          if (this.sounds[this.playing_sound_key] != null) {
            this.sounds[this.playing_sound_key].pause();
            this.sounds[this.playing_sound_key].currentTime = 0;
          }
          if ((ref = this.sounds[this._sound_key(sound)]) != null) {
            ref.play();
          }
          this.playing_sound_key = this._sound_key(sound);
          if (callback != null) {
            return callback();
          }
        } else {
          return this.register_sound(sound, true, callback);
        }
      };

      SoundHandler.prototype.register_sound = function(sound, play, callback) {
        var audio;
        if (play == null) {
          play = false;
        }
        if (callback == null) {
          callback = null;
        }
        if (this._sound_registered(sound)) {
          return;
        }
        this.registered_sounds[this._sound_key(sound)] = true;
        audio = new Audio();
        audio.src = this.options.sound_path.replace('(sound_id)', sound.id).replace('(version)', Date.parse(sound.updated_at) / 1000) + '.mp3';
        audio.preload = 'auto';
        audio.mozAudioChannelType = 'content';
        this.sounds[this._sound_key(sound)] = audio;
        if (play) {
          return this.play_sound(sound, callback);
        }
      };

      SoundHandler.prototype.release_all_sounds = function() {
        this.registered_sounds = {};
        return this.sounds = {};
      };

      SoundHandler.prototype._sound_key = function(sound) {
        return sound.id;
      };

      SoundHandler.prototype._sound_registered = function(sound) {
        return (this.registered_sounds[this._sound_key(sound)] != null) && this.registered_sounds[this._sound_key(sound)];
      };

      return SoundHandler;

    })();
    return new SoundHandler();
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
  "$httpProvider", "Constants", function($httpProvider, Constants) {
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
      url: '/review?lesson_id&skills&reload',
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
      url: '/articles/:lesson_id?show_back',
      views: {
        'logged_content': {
          templateUrl: "templates/lesson.html",
          controller: 'LessonCtrl'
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
        cordova: wait_cordova,
        authenticate: [
          'gateKeeper', function(gateKeeper) {
            return gateKeeper.check_anonymous();
          }
        ]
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
    return $urlRouterProvider.otherwise('/review');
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
    var $ionicPopup, $rootScope, $state, $window, authentication, deploy, platform, serverLogger;
    platform = $injector.get('platform');
    $state = $injector.get('$state');
    $rootScope = $injector.get('$rootScope');
    $window = $injector.get('$window');
    serverLogger = $injector.get('serverLogger');
    authentication = $injector.get('authentication');
    $scope.logout = function() {
      if (platform.is_mobile_app()) {
        $injector.get('$ionicLoading').show({
          template: '<ion-spinner></ion-spinner>'
        });
      }
      return authentication.logout().then(function() {
        if (platform.is_mobile_app()) {
          $injector.get('$ionicLoading').hide();
        }
        return $window.location.reload(true);
      });
    };
    $scope.go_back = function() {
      return $window.history.back();
    };
    if (platform.is_mobile_app()) {
      $injector.get('pushNotificationHandler').init();
      $ionicPopup = $injector.get('$ionicPopup');
      deploy = new Ionic.Deploy();
      if ($rootScope.current_user.user_type === 'tester') {
        deploy.setChannel("staging");
      } else if ($rootScope.current_user.user_type === 'new_change_eager') {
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
    var $rootScope, $state, $stateParams, authentication, flash, reset, serverLogger;
    $rootScope = $injector.get('$rootScope');
    $state = $injector.get('$state');
    $stateParams = $injector.get('$stateParams');
    authentication = $injector.get('authentication');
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
      return authentication.login($scope.user).then(function(user) {
        return $state.go('logged.review');
      }).then((function() {}), function(error) {
        reset();
        if (error.status === 422) {
          return flash.error = error.data.message;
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
        if (error.status === 422) {
          return $scope.point.validation_messages = error.data;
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
    var $location, $timeout, Constants, flash, httpApi, localStorageService, platform, soundHandler;
    httpApi = $injector.get('httpApi');
    $location = $injector.get('$location');
    localStorageService = $injector.get('localStorageService');
    platform = $injector.get('platform');
    $timeout = $injector.get('$timeout');
    flash = $injector.get('flash');
    soundHandler = $injector.get('soundHandler');
    Constants = $injector.get('Constants');
    soundHandler.setup({
      sound_path: Constants.api_endpoint + 'sounds/(sound_id)/(version)'
    });
    localStorageService.bind($scope, "search", {
      search_in: 'all',
      content: '',
      number_of_items: 20
    });
    $scope.result = {};
    if (platform.is_mobile_app) {
      $scope.set_search_in = function(search_in) {
        $scope.search.search_in = search_in;
        return $scope.do_search();
      };
    }
    $scope.$on('$stateChangeSuccess', function(event, toState, toParams, fromState, fromParams) {
      if (toState.name === 'logged.points' && (fromState.name === 'logged.add_point' || fromState.name === 'logged.edit_point')) {
        return $timeout((function() {
          return $scope.do_search();
        }), 400);
      }
    });
    httpApi.get('points/types').then(function(response) {
      return $scope.point_types = response.data;
    });
    $scope.do_search = function() {
      if ($scope.searching) {
        return;
      }
      $scope.result.points = [];
      $scope.search.page = 1;
      $scope.there_are_more = true;
      $scope.searching = true;
      return httpApi.get('points', {
        params: $scope.search
      }).then(function(response) {
        $scope.there_are_more = response.data.length === $scope.search.number_of_items;
        return $scope.result.points = response.data;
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
          $scope.there_are_more = response.data.length === $scope.search.number_of_items;
          $scope.result.points = $scope.result.points.concat(response.data);
          return $scope.$broadcast('scroll.infiniteScrollComplete');
        })["finally"](function() {
          return $scope.loading_more = false;
        });
      }
    };
    $scope.add_point_to_bag = function(point) {
      flash.dismiss(':all');
      $scope.adding_point = point;
      return httpApi.post('users/add_point_to_bag', {
        point_id: point.id
      }).then(function() {
        point.is_in_bag = true;
        return flash.info = "Đã thêm vào sổ từ";
      })["finally"](function() {
        return $scope.adding_point = null;
      });
    };
    $scope.remove_point_from_bag = function(point) {
      flash.dismiss(':all');
      $scope.removing_point = point;
      return httpApi.put('users/deactivate_point_in_bag', {
        point_id: point.id
      }).then(function() {
        point.is_in_bag = false;
        return flash.info = "Đã loại khỏi sổ từ";
      })["finally"](function() {
        return $scope.removing_point = null;
      });
    };
    $scope.destroy = function(point) {
      flash.dismiss(':all');
      $scope.destroying_point = point;
      return httpApi["delete"]('points/' + point.id).then(function() {
        $scope.result.points.splice($scope.result.points.indexOf(point), 1);
        return flash.info = "Đã xóa";
      })["finally"](function() {
        return $scope.destroying_point = null;
      });
    };
    $scope.edit = function(point) {
      return $location.url('edit_point?point_id=' + point.id);
    };
    $scope.add_new_point = function() {
      return $location.url('add_point?content=' + $scope.search.content);
    };
    $scope.play_sound = function(sound) {
      soundHandler.release_all_sounds(true);
      if (sound != null ? sound.has_data : void 0) {
        return soundHandler.play_sound(sound);
      }
    };
    return $scope.do_search();
  }
]);

app.controller('ProfileCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $rootScope, flash, httpApi;
    $rootScope = $injector.get('$rootScope');
    flash = $injector.get('flash');
    httpApi = $injector.get('httpApi');
    httpApi.get('users/' + $rootScope.current_user.id).then(function(response) {
      return $scope.user = response.data;
    });
    return $scope.update = function(formData) {
      flash.dismiss(':all');
      $scope.updating = true;
      return httpApi.upload({
        method: 'PUT',
        url: "users/update_profile",
        data: {
          user: $scope.user
        }
      }).then(function(response) {
        var auth_token;
        auth_token = $rootScope.current_user.auth_token;
        $scope.updating = false;
        $scope.user = response.data.current_user;
        $rootScope.current_user = $scope.user;
        $rootScope.current_user.auth_token = auth_token;
        return flash.info = response.data.message;
      }, function(error) {
        $scope.updating = false;
        if (error.status === 422) {
          return $scope.user.validation_messages = error.data;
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
      return httpApi.put("users/recover_password", {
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
        $scope.registering = false;
        if (error.status === 422) {
          return $scope.user.validation_messages = error.data;
        }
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
    var $filter, $state, $stateParams, $timeout, Constants, change_phase, check_first_listening, check_grammar_answer_of_choosing_type, check_grammar_answer_of_filling_in_type, check_spelling, check_translating, clear_grammar_answer_statuses_of_choosing_type, display_point, exampleAlternativeParser, finish_review, focus_input, httpApi, init_page, init_review, invalidPointDetector, load_points_of_lesson_for_previewing, load_review_data_from_server, next_point_without_checking, no_points, parse_example_alternatives, platform, play_sound, prepare_reminded_times, previewing_lesson, register_sounds, reset_states, restore_review_data, reviewDataStorer, reviewTracker, review_data_available_in_local_storage, reviewedSkillBuilder, right_answer_of_choosing_type_exist, serverLogger, set_correct_grammar_answer_of_choosing_type, set_correct_grammar_answer_of_filling_in_type, set_up_watches_and_subscribers, shake_review_pane, soundHandler, spelling_correct, store_review_data, strip_periods, switch_to_learning_mode, switch_to_reviewing_early_mode, translating_correct;
    $timeout = $injector.get('$timeout');
    $filter = $injector.get('$filter');
    $state = $injector.get('$state');
    $stateParams = $injector.get('$stateParams');
    reviewTracker = $injector.get('reviewTracker');
    soundHandler = $injector.get('soundHandler');
    serverLogger = $injector.get('serverLogger');
    httpApi = $injector.get('httpApi');
    Constants = $injector.get('Constants');
    platform = $injector.get('platform');
    invalidPointDetector = $injector.get('invalidPointDetector');
    reviewDataStorer = $injector.get('reviewDataStorer');
    reviewedSkillBuilder = $injector.get('reviewedSkillBuilder');
    exampleAlternativeParser = $injector.get('exampleAlternativeParser');
    previewing_lesson = $stateParams.lesson_id != null;
    $scope.review = {};
    $scope.states = {};
    $scope.states.spelling = '';
    $scope.states.mode = null;
    $scope.review_active = false;
    init_page = function() {
      soundHandler.setup({
        sound_path: Constants.api_endpoint + 'sounds/(sound_id)/(version)'
      });
      if (review_data_available_in_local_storage() && ($stateParams.reload == null)) {
        restore_review_data();
      } else {
        if (previewing_lesson) {
          load_points_of_lesson_for_previewing();
        } else {
          load_review_data_from_server();
        }
      }
      set_up_watches_and_subscribers();
      return httpApi.get('points/types').then(function(response) {
        return $scope.point_types = response.data;
      });
    };
    set_up_watches_and_subscribers = function() {
      return $scope.$watch("states", function() {
        if ($scope.review_active) {
          return store_review_data();
        }
      }, true);
    };
    load_review_data_from_server = function() {
      return httpApi.get('/reviews/init_review').then(function(response) {
        $scope.states.mode = response.data.mode;
        $scope.level_data = {
          around_levels: response.data.around_levels,
          current_score: response.data.score
        };
        $scope.due_points = response.data.due_points;
        $scope.total_points = response.data.total_points;
        $scope.states.show_reminding = false;
        return init_review({
          points: response.data.points
        });
      });
    };
    load_points_of_lesson_for_previewing = function() {
      var url;
      url = "/reviews/load_points_of_lesson_for_previewing?lesson_id=" + $stateParams.lesson_id;
      return httpApi.get(url).then(function(response) {
        $scope.states.mode = response.data.mode;
        $scope.level_data = {
          around_levels: response.data.around_levels,
          current_score: response.data.score
        };
        $scope.due_points = response.data.due_points;
        $scope.total_points = response.data.total_points;
        $scope.states.show_reminding = false;
        return init_review({
          points: response.data.points
        });
      });
    };
    init_review = function(data, points_restored) {
      if (points_restored == null) {
        points_restored = false;
      }
      register_sounds(data.points);
      if (previewing_lesson) {
        data.points = reviewedSkillBuilder.build_for_lesson_preview(data.points, $stateParams.skills);
      } else {
        data.points = reviewedSkillBuilder.build(data.points, $scope.states.mode);
      }
      reviewTracker.reset(data, change_phase);
      $scope.review_active = true;
      $scope.enable_window_keyup();
      $scope.current_point = null;
      $scope.review.number_of_points = reviewTracker.point_count();
      if (!points_restored) {
        $scope.states.mastered_skills = {};
        $scope.review.phase_ended = false;
        return display_point(reviewTracker.current_point());
      }
    };
    prepare_reminded_times = function() {
      var i, is_mastered, item, j, len, len1, mastered_skill, point_id_and_skill, reminded_times, results;
      reminded_times = reviewTracker.reminded_times();
      for (i = 0, len = reminded_times.length; i < len; i++) {
        item = reminded_times[i];
        is_mastered = false;
        for (mastered_skill in $scope.states.mastered_skills) {
          point_id_and_skill = mastered_skill.split(':');
          if (item.point_id === parseInt(point_id_and_skill[0]) && item.skill_symbol === point_id_and_skill[1]) {
            is_mastered = true;
          }
        }
        item.is_mastered = is_mastered;
      }
      results = [];
      for (j = 0, len1 = reminded_times.length; j < len1; j++) {
        item = reminded_times[j];
        if (item.skill_symbol !== 'dictating') {
          results.push(item);
        }
      }
      return results;
    };
    finish_review = function() {
      if (no_points()) {
        return;
      }
      $scope.review_active = false;
      $scope.disable_window_keyup();
      return httpApi.post('/reviews/process_review', {
        reminded_times: prepare_reminded_times(),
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
    $scope.track_action_data = function() {
      if (!$scope.current_point) {
        return {};
      }
      return {
        skill: $scope.current_point.reviewed_skill,
        point_id: $scope.current_point.id
      };
    };
    $scope.refresh = function() {
      $scope.$broadcast('scroll.refreshComplete');
      $scope.review_active = false;
      return load_review_data_from_server();
    };
    switch_to_learning_mode = function() {
      return $scope.states.mode = 'learning';
    };
    switch_to_reviewing_early_mode = function() {
      return $scope.states.mode = 'reviewing_early';
    };
    $scope.next_point = function() {
      if (check_first_listening()) {
        return;
      }
      $scope.states.show_reminding = false;
      $scope.states.recorded = null;
      if ($scope.current_point.reviewed_skill === 'spelling') {
        check_spelling();
      } else if ($scope.current_point.reviewed_skill === 'pronouncing') {
        play_sound();
        display_point(reviewTracker.next_point());
      } else if ($scope.current_point.reviewed_skill === 'grammar') {
        if ($scope.current_point.question.question_type === 'choosing') {
          check_grammar_answer_of_choosing_type();
        } else {
          check_grammar_answer_of_filling_in_type();
        }
      } else if ($scope.current_point.reviewed_skill === 'translating') {
        check_translating();
      } else if ($scope.current_point.reviewed_skill === 'speaking') {
        play_sound();
        display_point(reviewTracker.next_point());
      } else if ($scope.current_point.reviewed_skill === 'listening' || $scope.current_point.reviewed_skill === 'dictating') {
        display_point(reviewTracker.next_point());
      }
      return invalidPointDetector.detect($scope.current_point);
    };
    next_point_without_checking = function() {
      reset_states();
      return display_point(reviewTracker.next_point());
    };
    reset_states = function() {
      $scope.states.show_reminding = false;
      $scope.states.recorded = null;
      $scope.states.spelling = '';
      return $scope.states.answer = '';
    };
    $scope.previous_point = function() {
      reset_states();
      $scope.review.phase_ended = false;
      return display_point(reviewTracker.previous_point());
    };
    $scope.remind_point = function() {
      if (check_first_listening()) {
        return;
      }
      $scope.states.show_reminding = true;
      $scope.states.example_alternatives = parse_example_alternatives();
      if ($scope.current_point.reviewed_skill === 'grammar') {
        if ($scope.current_point.question.question_type === 'choosing') {
          set_correct_grammar_answer_of_choosing_type();
        } else {
          set_correct_grammar_answer_of_filling_in_type();
        }
      }
      reviewTracker.record_reminding();
      if (['spelling', 'pronouncing', 'speaking'].indexOf($scope.current_point.reviewed_skill) !== -1) {
        return play_sound();
      }
    };
    $scope.mark_as_mastered = function() {
      $scope.states.mastered_skills[$scope.current_point.id + ":" + $scope.current_point.reviewed_skill] = true;
      reviewTracker.clear_reminding();
      return next_point_without_checking();
    };
    $scope.mark_as_unmastered = function() {
      return delete $scope.states.mastered_skills[$scope.current_point.id + ":" + $scope.current_point.reviewed_skill];
    };
    check_first_listening = function() {
      if ($scope.states.first_listening) {
        $scope.play_sound_for_first_listening();
        return true;
      } else {
        return false;
      }
    };
    check_spelling = function() {
      if (spelling_correct()) {
        play_sound();
        display_point(reviewTracker.next_point());
        return $scope.states.spelling = '';
      } else {
        return shake_review_pane();
      }
    };
    check_translating = function() {
      if (translating_correct()) {
        display_point(reviewTracker.next_point());
        return $scope.states.spelling = '';
      } else {
        return shake_review_pane();
      }
    };
    spelling_correct = function() {
      return $scope.current_point.content.toLowerCase() === $scope.states.spelling.toLowerCase().replace(/\s+/g, ' ');
    };
    translating_correct = function() {
      var correct, correct_sentences, i, len, sentence, strip_input, strip_sentence;
      correct_sentences = parse_example_alternatives();
      correct = false;
      strip_input = strip_periods($scope.states.spelling || '');
      for (i = 0, len = correct_sentences.length; i < len; i++) {
        sentence = correct_sentences[i];
        strip_sentence = strip_periods(sentence);
        if (strip_input === strip_sentence) {
          correct = true;
          break;
        }
      }
      return correct;
    };
    parse_example_alternatives = function() {
      var alternative, alternatives, i, j, len, len1, parsed_alternative, ref, ref1;
      alternatives = [];
      if ($scope.current_point.main_example != null) {
        alternatives = [$scope.current_point.main_example.content];
        ref = $scope.current_point.main_example.alternatives;
        for (i = 0, len = ref.length; i < len; i++) {
          alternative = ref[i];
          ref1 = exampleAlternativeParser.parse(alternative.content);
          for (j = 0, len1 = ref1.length; j < len1; j++) {
            parsed_alternative = ref1[j];
            alternatives.push(parsed_alternative);
          }
        }
      }
      return alternatives;
    };
    strip_periods = function(content) {
      return content.replace(/[.,?!:;'"]+/g, '').toLowerCase().replace(/\s+/g, ' ').replace(/\s+$/, '').replace(/^\s+/, '');
    };
    check_grammar_answer_of_choosing_type = function() {
      clear_grammar_answer_statuses_of_choosing_type();
      if ($scope.states.chosen_answer_id == null) {
        return shake_review_pane();
      } else if (right_answer_of_choosing_type_exist() && parseInt($scope.states.chosen_answer_id, 10) !== $scope.current_point.question.right_answer_id) {
        $scope.states.answer_with_wrong_status_id = $scope.states.chosen_answer_id;
        return shake_review_pane();
      } else {
        return display_point(reviewTracker.next_point());
      }
    };
    check_grammar_answer_of_filling_in_type = function() {
      var answer;
      answer = $scope.states.answer != null ? $scope.states.answer : '';
      if (answer.toLowerCase() === $scope.current_point.question.answer.toLowerCase()) {
        $scope.states.answer = '';
        return display_point(reviewTracker.next_point());
      } else {
        return shake_review_pane();
      }
    };
    clear_grammar_answer_statuses_of_choosing_type = function() {
      $scope.states.answer_with_wrong_status_id = null;
      return $scope.states.answer_with_right_status_id = null;
    };
    set_correct_grammar_answer_of_choosing_type = function() {
      clear_grammar_answer_statuses_of_choosing_type();
      $scope.states.chosen_answer_id = $scope.current_point.question.right_answer_id;
      return $scope.states.answer_with_right_status_id = $scope.current_point.question.right_answer_id;
    };
    set_correct_grammar_answer_of_filling_in_type = function() {
      return $scope.states.answer = $scope.current_point.question.answer;
    };
    right_answer_of_choosing_type_exist = function() {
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
      $scope.review.shake_pane = true;
      return focus_input();
    };
    play_sound = function() {
      var ref, ref1, ref2;
      if ($scope.current_point.reviewed_skill !== 'spelling' && $scope.current_point.reviewed_skill !== 'pronouncing') {
        if ((ref = $scope.current_point.main_example) != null ? (ref1 = ref.sound) != null ? ref1.has_data : void 0 : void 0) {
          return soundHandler.play_sound($scope.current_point.main_example.sound);
        }
      } else {
        if ((ref2 = $scope.current_point.sound) != null ? ref2.has_data : void 0) {
          return soundHandler.play_sound($scope.current_point.sound);
        }
      }
    };
    $scope.play_sound_for_first_listening = function() {
      play_sound();
      return $scope.states.first_listening = false;
    };
    $scope.play_sound = play_sound;
    change_phase = function() {
      $scope.review.phase_ended = true;
      if (!previewing_lesson) {
        return finish_review();
      }
    };
    $scope.enable_window_keyup = function() {
      return $scope.window_keyup_enabled = true;
    };
    $scope.disable_window_keyup = function() {
      return $scope.window_keyup_enabled = false;
    };
    register_sounds = function(points) {
      var i, len, point, ref, ref1, ref2, results;
      soundHandler.release_all_sounds();
      results = [];
      for (i = 0, len = points.length; i < len; i++) {
        point = points[i];
        if ((ref = point.sound) != null ? ref.has_data : void 0) {
          soundHandler.register_sound(point.sound);
        }
        if ((ref1 = point.main_example) != null ? (ref2 = ref1.sound) != null ? ref2.has_data : void 0 : void 0) {
          results.push(soundHandler.register_sound(point.main_example.sound));
        } else {
          results.push(void 0);
        }
      }
      return results;
    };
    no_points = function() {
      return reviewTracker.points.length === 0;
    };
    display_point = function(point) {
      var ref;
      if ($scope.review.phase_ended) {
        return;
      }
      $scope.states.first_listening = ((ref = $scope.current_point) != null ? ref.reviewed_skill : void 0) !== 'listening' && point.reviewed_skill === 'listening';
      $scope.states.chosen_answer_id = null;
      $scope.states.current_point_id = point.id;
      focus_input();
      $scope.current_point = point;
      $scope.review.current_index = reviewTracker.index_of_current_point();
      if ($scope.current_point.reviewed_skill === 'listening' && !$scope.states.first_listening) {
        return play_sound();
      }
    };
    focus_input = function() {
      return $scope.states.focus_input = Math.random();
    };
    store_review_data = function() {
      return reviewDataStorer.store($scope.states, reviewTracker.data());
    };
    restore_review_data = function() {
      var skill, skills, stored_data;
      stored_data = reviewDataStorer.restore();
      skills = (function() {
        var i, len, ref, results;
        ref = stored_data.review_data.skills;
        results = [];
        for (i = 0, len = ref.length; i < len; i++) {
          skill = ref[i];
          if (skill[1] !== 'dictating') {
            results.push(skill);
          }
        }
        return results;
      })();
      return httpApi.post('/reviews/load_points_being_reivewed', {
        mode: stored_data.states.mode,
        skills: skills
      }).then(function(response) {
        $scope.states = stored_data.states;
        $scope.level_data = {
          around_levels: response.data.around_levels,
          current_score: response.data.score
        };
        $scope.total_points = response.data.total_points;
        $scope.due_points = response.data.due_points;
        stored_data.review_data.points = response.data.points;
        init_review(stored_data.review_data, true);
        $scope.current_point = reviewTracker.current_point();
        return $scope.review.current_index = reviewTracker.index_of_current_point();
      }, function(response) {
        return load_review_data_from_server();
      });
    };
    review_data_available_in_local_storage = function() {
      return reviewDataStorer.review_data_available();
    };
    return $timeout(function() {
      return init_page();
    });
  }
]);

app.controller('TestCtrl', [
  '$scope', '$injector', function($scope, $injector) {
    var $http, $rootScope, $timeout, authentication, exampleAlternativeParser, httpApi, invalidPointDetector, serverLoger;
    $http = $injector.get('$http');
    $rootScope = $injector.get('$rootScope');
    $timeout = $injector.get('$timeout');
    invalidPointDetector = $injector.get('invalidPointDetector');
    exampleAlternativeParser = $injector.get('exampleAlternativeParser');
    authentication = $injector.get('authentication');
    httpApi = $injector.get('httpApi');
    serverLoger = $injector.get('serverLogger');
    $scope.create_failed_request = function() {
      return httpApi.post('wrong_url', {
        a: 1,
        b: 2
      }, {
        abc: 123
      });
    };
    $scope.action_data = {
      a: 'a value',
      b: 'another value'
    };
    $scope.set_validation_messages = function() {
      return $scope.validation_messages = {
        first_name: ["It is required"]
      };
    };
    $scope.login = function() {
      return authentication.login({
        email: 'dangquocvi@hotmail.com',
        password: 'vidaica'
      }).then(function(user) {
        console.log(user);
        return $rootScope.current_user = user;
      }, function(error) {
        return console.log(error.data);
      });
    };
    $scope.logout = function() {
      return authentication.logout().then(function() {
        return console.log("Already out!");
      }, function(error) {
        return console.log(error);
      });
    };
    $scope.log_current_user = function() {
      return authentication.current_user().then(function(user) {
        return console.log(user);
      }, function(error) {
        return console.log(error);
      });
    };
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
    $scope.source = "Are you a student? I ha.ve $20000. Let's go";
    $scope.dests = ["are you an student? I have $20,000. Lets go."];
    $scope.test = {};
    $scope.test.s_model = 'AAA';
    $scope.content = "I love her more than {...} can say";
    return $scope.answer = 'AA';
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

var directive, i, len, ref;

ref = ['button', 'btn', 'i', 'a'];
for (i = 0, len = ref.length; i < len; i++) {
  directive = ref[i];
  app.directive(directive, [
    '$state', '$timeout', function($state, $timeout) {
      return {
        restrict: 'EC',
        link: function(scope, element, attrs) {
          return $timeout(function() {
            var tracked_parent;
            if ((attrs.trackAction == null) && (attrs.noTrackAction == null) && !element.hasClass('disable-pointer-events')) {
              tracked_parent = element.closest('[x-track-action], [x-no-track-action]');
              if (tracked_parent.length === 0) {
                console.log("Potential untracked action: (" + $state.current.name + ") " + (typeof jQuery === "function" ? jQuery('<div>').append(element.clone()).html() : void 0));
                return element.css({
                  border: 'solid red 5px',
                  lineHeight: '2em'
                }).show();
              }
            }
          }, 2000);
        }
      };
    }
  ]);
}


/*
 angular-diff-match-patch
 http://amweiss.github.io/angular-diff-match-patch/
 @license: MIT
 */

/* global DIFF_INSERT, DIFF_DELETE, DIFF_EQUAL, diff_match_patch */
angular.module('diff-match-patch', []).factory('dmp', function() {
  var assertArgumentsIsStrings, charsToWords, createHtmlFromDiffs, createHtmlLines, diffAttrName, diffClass, diffSymbol, diffTag, diffWords, displayType, getHtmlPrefix, getHtmlSuffix, getTagAttrs, isEmptyObject, wordsToChars;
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
      var chars, i, len, word, wordArrayLength, words;
      text = text.replace(/\s/, ' ');
      chars = '';
      wordArrayLength = wordArray.length;
      words = text.split(/([\s|\.\?\,\!\:\"\'])/);
      for (i = 0, len = words.length; i < len; i++) {
        word = words[i];
        if (word !== "") {
          if ((wordHash.hasOwnProperty ? wordHash.hasOwnProperty(word) : wordHash[word] !== void 0)) {
            chars += String.fromCharCode(wordHash[word]);
          } else {
            chars += String.fromCharCode(wordArrayLength);
            wordHash[word] = wordArrayLength;
            wordArray[wordArrayLength++] = word;
          }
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
  diffWords = function(left, right) {
    var a, dmp, text1, text2;
    dmp = new diff_match_patch;
    a = wordsToChars(left, right);
    text1 = a.chars1;
    text2 = a.chars2;
    return {
      diffs: dmp.diff_main(text1, text2),
      wordArray: a.wordArray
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
      var case_insensitive_diffs, diffs, i, index, len, next_operation, operation, previous_operation, ref, wordContainsOnlyPeriods, wordsAreNumbersAndMatch, wordsCaseInsensitiveMatch, wordsMatch;
      wordsMatch = function(word1, word2) {
        return wordsAreNumbersAndMatch(word1, word2) || wordsCaseInsensitiveMatch(word1, word2);
      };
      wordsAreNumbersAndMatch = function(word1, word2) {
        return word1 === word2;
      };
      wordsCaseInsensitiveMatch = function(word1, word2) {
        return word1.toLowerCase() === word2.toLowerCase();
      };
      wordContainsOnlyPeriods = function(word) {
        return word.replace(/[.,?!:;'"]+/g, '') === '';
      };
      if (assertArgumentsIsStrings(left, right)) {
        diffs = diffWords(left, right);
        charsToWords(diffs.diffs, diffs.wordArray);
        case_insensitive_diffs = [];
        ref = diffs.diffs;
        for (index = i = 0, len = ref.length; i < len; index = ++i) {
          operation = ref[index];
          previous_operation = diffs.diffs[index - 1];
          next_operation = diffs.diffs[index + 1];
          if (operation[0] === -1 && (next_operation != null) && (wordsMatch(operation[1], next_operation[1]) || wordContainsOnlyPeriods(operation[1]))) {
            operation[0] = 0;
          }
          if (operation[0] === +1 && (previous_operation != null) && (wordsMatch(operation[1], previous_operation[1]) || wordContainsOnlyPeriods(operation[1]))) {
            continue;
          }
          case_insensitive_diffs.push(operation);
        }
        return createHtmlFromDiffs(case_insensitive_diffs, displayType.INSDEL, options);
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
          var dest, dests, left, nearestDest;
          left = scope.left || '';
          dests = scope.right || [''];
          dests = (function() {
            var i, len, results;
            results = [];
            for (i = 0, len = dests.length; i < len; i++) {
              dest = dests[i];
              results.push(dest != null ? dest : '');
            }
            return results;
          })();
          nearestDest = dmp.findNearestDiff(left, dests);
          iElement.html(dmp.createWordDiffHtml(left + ' ', nearestDest + ' ', scope.options));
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

app.directive('insertInput', [
  '$compile', '$timeout', function($compile, $timeout) {
    return {
      restrict: 'A',
      scope: {
        content: '=',
        linkInputTo: '=',
        focusWhen: '=',
        widthSpecifier: '='
      },
      link: function(scope, element, attrs) {
        scope.$watch('content', function() {
          if ((scope.content != null)) {
            element.html(scope.content.replace('{...}', "<input ng-model='linkInputTo' class='answer_input' x-stop-propagating-of-backward-and-forward-keys-keyup-event />"));
            return $compile(element.contents())(scope);
          }
        });
        scope.$watch('focusWhen', function() {
          return $timeout(function() {
            return element.find('.answer_input').focus();
          });
        });
        return scope.$watch('widthSpecifier', function() {
          var width;
          if (scope.widthSpecifier != null) {
            width = Math.ceil(scope.widthSpecifier.length / 2);
            width = (width < 4 ? 4 : width);
            width = (width > 10 ? 10 : width);
            return element.find('.answer_input').css('width', width + 'em');
          }
        });
      }
    };
  }
]);

app.directive('resetValidationMessageOnChange', function() {
  return {
    restrict: 'A',
    require: 'ngModel',
    link: function(scope, elm, attrs) {
      var form;
      form = elm.inheritedData('$formController');
      if (!form) {
        return;
      }
      return scope.$watch(attrs.ngModel, function() {
        form[attrs.name].$error[attrs.name] = null;
        return form[attrs.name].$invalid = false;
      });
    }
  };
});

app.directive('serverValidationMessageCollector', function() {
  return {
    link: function(scope, element, attr) {
      var form;
      form = element.inheritedData('$formController');
      if (!form) {
        return;
      }
      return scope.$watch(attr.serverValidationMessageCollector, function(errors) {
        var key, messages, results;
        console.log('here');
        if (!errors) {
          return;
        }
        results = [];
        for (key in errors) {
          messages = errors[key];
          if ((form[key] != null)) {
            console.log(key);
            form[key].$error[key] = messages[0];
            results.push(form[key].$invalid = true);
          } else {
            results.push(void 0);
          }
        }
        return results;
      });
    }
  };
});

app.directive('speech', [
  'dmp', '$rootScope', '$timeout', function(dmp, $rootScope, $timeout) {
    return {
      restrict: 'A',
      scope: {
        speech_model: '=speechModel',
        on_start: '&onStart'
      },
      link: function(scope, element, attrs) {
        var broadcast_speech_recognition_stopped, speech_recognition_stopped, start_listening, timeout_broadcast_speech_recognition_stopped, trigger;
        if (typeof annyang !== "undefined" && annyang !== null) {
          start_listening = function() {
            if (scope.on_start != null) {
              scope.$apply(scope.on_start);
            }
            scope.listening = true;
            if (!annyang.isListening()) {
              annyang.start({
                continuous: true
              });
            }
            return element.removeClass(attrs.speechInactiveClasses).addClass(attrs.speechActiveClasses);
          };
          speech_recognition_stopped = function() {
            scope.listening = false;
            return element.removeClass(attrs.speechActiveClasses).addClass(attrs.speechInactiveClasses);
          };
          broadcast_speech_recognition_stopped = function() {
            return $rootScope.$broadcast('speech_recognition_stopped');
          };
          timeout_broadcast_speech_recognition_stopped = function() {
            return $timeout(broadcast_speech_recognition_stopped, 1000);
          };
          annyang.addCallback('errorNetwork', timeout_broadcast_speech_recognition_stopped);
          annyang.addCallback('errorPermissionBlocked', timeout_broadcast_speech_recognition_stopped);
          annyang.addCallback('errorPermissionDenied', timeout_broadcast_speech_recognition_stopped);
          annyang.setLanguage('en-US');
          annyang.addCallback('result', function(phrases) {
            if (scope.listening) {
              scope.$apply(function() {
                scope.speech_model = phrases[0];
                return annyang.abort();
              });
              return broadcast_speech_recognition_stopped();
            }
          });
          speech_recognition_stopped();
          trigger = attrs.speechTriggerId != null ? angular.element('#' + attrs.speechTriggerId) : element;
          trigger.on('click', function() {
            if (!scope.listening) {
              return start_listening();
            } else {
              annyang.abort();
              return broadcast_speech_recognition_stopped();
            }
          });
          scope.$on('$destroy', function() {
            annyang.abort();
            return annyang.removeCallback();
          });
          return scope.$on('speech_recognition_stopped', function() {
            return speech_recognition_stopped();
          });
        } else {
          return element.addClass(attrs.speechUnavailableClasses);
        }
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
        var loadImage, remove_slashes_at_the_beginning;
        loadImage = function() {
          var img, img_src;
          if ((scope.svSrc != null) && scope.svSrc !== "") {
            img_src = Constants.asset_host + remove_slashes_at_the_beginning(scope.svSrc);
            element.hide();
            img = new Image();
            img.src = img_src;
            return img.onload = function() {
              element.attr('src', img_src).show();
              return img = null;
            };
          }
        };
        scope.$watch('svSrc', function() {
          return loadImage();
        });
        return remove_slashes_at_the_beginning = function(url) {
          return url.replace(/^(\s)*(\/)*/, '');
        };
      }
    };
  }
]);

app.directive('trackAction', [
  'actionTracker', '$timeout', function(actionTracker, $timeout) {
    return {
      restrict: 'A',
      link: function(scope, element, attrs) {
        return element.on("click", function() {
          return $timeout(function() {
            return actionTracker.track({
              action: attrs.trackAction,
              action_data: attrs.actionData
            });
          }, 100);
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
        var message, ref, serverLogger;
        if (error.status !== 401 && (error.config != null) && !((ref = error.config) != null ? ref.ignore_response_error_interceptor : void 0)) {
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
      if ((message == null) || message === '') {
        return;
      }
      angular.forEach(_options.subscribers, function(subscriber) {
        var matchesId, matchesType;
        matchesType = !subscriber.type || subscriber.type === type;
        matchesId = !_options.id && !subscriber.id || subscriber.id === _options.id;
        if (matchesType && matchesId) {
          return subscriber.cb(message, type);
        }
      });
    };
    this.clean = function() {
      _success = null;
      _info = null;
      _warn = null;
      _error = null;
      return _type = null;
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

app.factory('actionTracker', [
  '$injector', function($injector) {
    var $state, ActionTracker, date, deviceDetector, httpApi;
    httpApi = $injector.get('httpApi');
    date = $injector.get('date');
    $state = $injector.get('$state');
    deviceDetector = $injector.get('deviceDetector');
    ActionTracker = (function() {
      function ActionTracker() {}

      ActionTracker.prototype.track = function(action) {
        var device_info;
        device_info = "Device: " + deviceDetector.device;
        device_info += " | OS: " + deviceDetector.os;
        device_info += " | OS Version: " + deviceDetector.os_version;
        device_info += " | Browser: " + deviceDetector.browser;
        device_info += " | Browser Version: " + deviceDetector.browser_version;
        action.action_time = date.current_timestamp();
        action.view = $state.current.name;
        action.device = device_info;
        return httpApi.post("user_ui_actions", {
          user_ui_action: action
        });
      };

      return ActionTracker;

    })();
    return new ActionTracker();
  }
]);

app.factory('authentication', [
  '$injector', function($injector) {
    var $q, $rootScope, Authentication, httpApi, localStorageService;
    $q = $injector.get('$q');
    $rootScope = $injector.get('$rootScope');
    httpApi = $injector.get('httpApi');
    localStorageService = $injector.get('localStorageService');
    Authentication = (function() {
      function Authentication() {}

      Authentication.prototype.login = function(credentials) {
        var deferred;
        deferred = $q.defer();
        httpApi.post('sessions', {
          user: credentials
        }).then((function(_this) {
          return function(response) {
            var user;
            user = response.data;
            _this._set_current_user(user);
            return deferred.resolve(user);
          };
        })(this), function(error) {
          return deferred.reject(error);
        });
        return deferred.promise;
      };

      Authentication.prototype.logout = function() {
        var deferred;
        deferred = $q.defer();
        this.current_user().then((function(_this) {
          return function(current_user) {
            return httpApi["delete"]('sessions/' + current_user.auth_token).then(function() {
              _this._unset_current_user();
              return deferred.resolve();
            }, function(error) {
              return deferred.reject(error);
            });
          };
        })(this), function() {
          return deferred.reject(null);
        });
        return deferred.promise;
      };

      Authentication.prototype.current_user = function() {
        var credentials, deferred, user;
        deferred = $q.defer();
        if ($rootScope.current_user != null) {
          deferred.resolve($rootScope.current_user);
        } else if (localStorageService.get('current_user') != null) {
          user = localStorageService.get('current_user');
          credentials = {
            user_id: user.id,
            auth_token: user.auth_token
          };
          httpApi.post('sessions/authenticate_by_token', {
            user: credentials
          }).then((function(_this) {
            return function(response) {
              user = response.data;
              _this._set_current_user(user);
              return deferred.resolve(user);
            };
          })(this), function(error) {
            return deferred.reject(error);
          });
        } else {
          deferred.reject(null);
        }
        return deferred.promise;
      };

      Authentication.prototype.request_anonymous_token = function() {
        var anonymous_token, deferred;
        deferred = $q.defer();
        if (localStorageService.get('is_active_user') != null) {
          deferred.resolve();
        } else {
          anonymous_token = $rootScope.current_anonymous_token || localStorageService.get('current_anonymous_token');
          if (anonymous_token != null) {
            this._set_current_anonymous_token(anonymous_token);
            deferred.resolve(anonymous_token);
          } else {
            httpApi.post('sessions/create_anonymous').then((function(_this) {
              return function(response) {
                _this._set_current_anonymous_token(response.data.auth_token);
                return deferred.resolve(response.data.auth_token);
              };
            })(this), function(error) {
              return deferred.reject(error);
            });
          }
        }
        return deferred.promise;
      };

      Authentication.prototype._set_current_user = function(user) {
        $rootScope.current_user = user;
        localStorageService.set('current_user', user);
        localStorageService.set('is_active_user', true);
        return this._unset_current_anonymous_token();
      };

      Authentication.prototype._unset_current_user = function() {
        $rootScope.current_user = null;
        return localStorageService.remove('current_user');
      };

      Authentication.prototype._set_current_anonymous_token = function(token) {
        $rootScope.current_anonymous_token = token;
        return localStorageService.set('current_anonymous_token', token);
      };

      Authentication.prototype._unset_current_anonymous_token = function() {
        $rootScope.current_anonymous_token = null;
        return localStorageService.remove('current_anonymous_token');
      };

      return Authentication;

    })();
    return new Authentication();
  }
]);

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

app.factory('exampleAlternativeParser', [
  function() {
    var ExampleAlternativeParser;
    ExampleAlternativeParser = (function() {
      function ExampleAlternativeParser() {}

      ExampleAlternativeParser.prototype.parse = function(example_alternative) {
        var match, paterns;
        paterns = [];
        while (match = example_alternative.match(/\{[^{}]+\}/)) {
          paterns[paterns.length] = match[0];
          example_alternative = example_alternative.replace(/\{[^{}]+\}/, "[" + (paterns.length - 1) + "]");
        }
        return this.replace_tokens([example_alternative], paterns, 0);
      };

      ExampleAlternativeParser.prototype.replace_tokens = function(initial_alternatives, paterns, at_index) {
        var i, initial_string, j, len, len1, replace, result_strings, token, tokens;
        if (at_index > paterns.length - 1) {
          return initial_alternatives;
        }
        result_strings = [];
        for (i = 0, len = initial_alternatives.length; i < len; i++) {
          initial_string = initial_alternatives[i];
          replace = paterns[at_index].replace(/^\{/, '').replace(/\}$/, '');
          tokens = replace.split('|');
          for (j = 0, len1 = tokens.length; j < len1; j++) {
            token = tokens[j];
            token = token.replace(/^ /, '').replace(/ $/, '');
            result_strings.push(initial_string.replace("[" + at_index + "]", token));
          }
        }
        return this.replace_tokens(result_strings, paterns, at_index + 1);
      };

      return ExampleAlternativeParser;

    })();
    return new ExampleAlternativeParser;
  }
]);

app.factory('gateKeeper', [
  '$injector', function($injector) {
    var $q, $state, $timeout, GateKeeper, authentication;
    $q = $injector.get('$q');
    $timeout = $injector.get('$timeout');
    $state = $injector.get('$state');
    authentication = $injector.get('authentication');
    GateKeeper = (function() {
      function GateKeeper() {}

      GateKeeper.prototype.check = function(force_login) {
        var deferred;
        if (force_login == null) {
          force_login = true;
        }
        deferred = $q.defer();
        authentication.current_user().then(function(user) {
          return deferred.resolve();
        }, function() {
          $timeout(function() {
            return $state.go('anonymous.login');
          });
          return deferred.reject();
        });
        return deferred.promise;
      };

      GateKeeper.prototype.check_anonymous = function() {
        var deferred;
        deferred = $q.defer();
        authentication.request_anonymous_token().then(function() {
          return deferred.resolve();
        }, function() {
          return deferred.resolve();
        });
        return deferred.promise;
      };

      return GateKeeper;

    })();
    return new GateKeeper();
  }
]);

app.factory("httpApi", [
  '$http', '$rootScope', 'Upload', 'Constants', function($http, $rootScope, Upload, Constants) {
    var add_authentication_headers, api_url, httpApi, remove_slashes_at_the_beginning, strip_null_values;
    httpApi = function(config) {
      add_authentication_headers(config);
      config.url = api_url(config.url);
      return $http(config);
    };
    httpApi.get = function(url, config) {
      config = config || {};
      add_authentication_headers(config);
      return $http.get(api_url(url), config);
    };
    httpApi.post = function(url, data, config) {
      config = config || {};
      add_authentication_headers(config);
      return $http.post(api_url(url), data, config);
    };
    httpApi.put = function(url, data, config) {
      config = config || {};
      add_authentication_headers(config);
      return $http.put(api_url(url), data, config);
    };
    httpApi["delete"] = function(url, config) {
      config = config || {};
      add_authentication_headers(config);
      return $http["delete"](api_url(url), config);
    };
    httpApi.upload = function(config) {
      config.url = api_url(config.url);
      add_authentication_headers(config);
      strip_null_values(config.data);
      return Upload.upload(config);
    };
    strip_null_values = function(object) {
      var key, results, value;
      results = [];
      for (key in object) {
        value = object[key];
        if (value === null) {
          results.push(delete object[key]);
        } else if (typeof value === "object") {
          results.push(strip_null_values(value));
        } else {
          results.push(void 0);
        }
      }
      return results;
    };
    remove_slashes_at_the_beginning = function(url) {
      return url.replace(/^(\s)*(\/)*/, '');
    };
    api_url = function(url) {
      return Constants.api_endpoint + remove_slashes_at_the_beginning(url);
    };
    add_authentication_headers = function(config) {
      config.headers = {};
      config.headers['API-VERSION'] = Constants.api_version;
      if (($rootScope.current_user != null)) {
        config.headers['AUTH-USER-ID'] = $rootScope.current_user.id;
        return config.headers['AUTH-TOKEN'] = $rootScope.current_user.auth_token;
      } else if (($rootScope.current_anonymous_token != null)) {
        return config.headers['AUTH-TOKEN'] = $rootScope.current_anonymous_token;
      }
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
          if (point.is_valid) {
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
        return 'review_data_of_user_' + $rootScope.current_user.id;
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
      this.reminded_indexes = data.reminded_indexes || {};
      this.end_turn = end_turn || null;
      return this.current_index = data.current_index || 0;
    };

    ReviewTracker.prototype.data = function() {
      var point, point_ids, skills;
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
      skills = (function() {
        var j, len, ref, results;
        ref = this.points;
        results = [];
        for (j = 0, len = ref.length; j < len; j++) {
          point = ref[j];
          results.push([point.id, point.reviewed_skill]);
        }
        return results;
      }).call(this);
      return {
        point_ids: point_ids,
        skills: skills,
        turn: this.turn,
        big_turn: this.big_turn,
        reminded_indexes: this.reminded_indexes,
        current_index: this.current_index
      };
    };

    ReviewTracker.prototype.current_point = function() {
      return this.points[this.current_index];
    };

    ReviewTracker.prototype.next_point = function() {
      var previous_big_turn, previous_point;
      previous_point = this.current_point();
      previous_big_turn = this.big_turn;
      this._next();
      if (this.current_point().id === previous_point.id && this.current_point().reviewed_skill === previous_point.reviewed_skill && this.big_turn === previous_big_turn) {
        this._next();
      }
      return this.current_point();
    };

    ReviewTracker.prototype.previous_point = function() {
      this._previous();
      return this.current_point();
    };

    ReviewTracker.prototype.record_reminding = function() {
      var ref;
      if (!(this.turn in this.reminded_indexes)) {
        this.reminded_indexes[this.turn] = [];
      }
      if (ref = this.current_index, indexOf.call(this.reminded_indexes[this.turn], ref) < 0) {
        return this.reminded_indexes[this.turn].push(this.current_index);
      }
    };

    ReviewTracker.prototype.clear_reminding = function() {
      var index;
      if (this.reminded_indexes[this.turn] != null) {
        return this.reminded_indexes[this.turn] = (function() {
          var j, len, ref, results;
          ref = this.reminded_indexes[this.turn];
          results = [];
          for (j = 0, len = ref.length; j < len; j++) {
            index = ref[j];
            if (index !== this.current_index) {
              results.push(index);
            }
          }
          return results;
        }).call(this);
      }
    };

    ReviewTracker.prototype.reminded_times = function() {
      var index, indexes, j, k, key, len, len1, point, point_id, ref, ref1, reminded_times, reminded_times_arr, reviewed_skill, skill_id, splits, times, turn;
      reminded_times = {};
      ref = this.reminded_indexes;
      for (turn in ref) {
        indexes = ref[turn];
        for (j = 0, len = indexes.length; j < len; j++) {
          index = indexes[j];
          point = this.points[index];
          key = point.id + "_" + point.reviewed_skill + (point.skill_id != null ? "_" + point.skill_id : "");
          if (reminded_times[key] != null) {
            reminded_times[key] += 1;
          } else {
            reminded_times[key] = 1;
          }
        }
      }
      ref1 = this.points;
      for (k = 0, len1 = ref1.length; k < len1; k++) {
        point = ref1[k];
        key = point.id + "_" + point.reviewed_skill + (point.skill_id != null ? "_" + point.skill_id : "");
        if (reminded_times[key] == null) {
          reminded_times[key] = 0;
        }
      }
      reminded_times_arr = [];
      for (key in reminded_times) {
        times = reminded_times[key];
        splits = key.split('_');
        point_id = parseInt(splits[0]);
        reviewed_skill = splits[1];
        skill_id = parseInt(splits[2]);
        reminded_times_arr.push({
          point_id: point_id,
          skill_symbol: reviewed_skill,
          skill_id: skill_id,
          reminded_times: times
        });
      }
      return reminded_times_arr;
    };

    ReviewTracker.prototype.point_count = function() {
      return this.points.length;
    };

    ReviewTracker.prototype.index_of_current_point = function() {
      return this.current_index;
    };

    ReviewTracker.prototype._next = function() {
      var active_indexes, i, index, j, ref, ref1;
      index = this.current_index + 1;
      active_indexes = this._active_indexes();
      while (true) {
        for (i = j = ref = index, ref1 = this.points.length; ref <= ref1 ? j < ref1 : j > ref1; i = ref <= ref1 ? ++j : --j) {
          if (indexOf.call(active_indexes, i) >= 0) {
            index = i;
            break;
          }
        }
        if (index < this.points.length && indexOf.call(active_indexes, index) >= 0) {
          break;
        } else {
          if ((this.reminded_indexes[this.turn] == null) || this.reminded_indexes[this.turn].length === 0) {
            if (this.end_turn != null) {
              this.end_turn(this.big_turn);
            }
            this.big_turn += 1;
          }
          this.turn += 1;
          index = 0;
          active_indexes = this._active_indexes();
        }
      }
      return this.current_index = index;
    };

    ReviewTracker.prototype._previous = function() {
      var active_indexes, index, results;
      index = this.current_index;
      active_indexes = this._active_indexes();
      results = [];
      while (index > 0) {
        index -= 1;
        if (indexOf.call(active_indexes, index) >= 0) {
          this.current_index = index;
          break;
        } else {
          results.push(void 0);
        }
      }
      return results;
    };

    ReviewTracker.prototype._active_indexes = function() {
      var active_indexes, index, point;
      active_indexes = this.reminded_indexes[(this.turn - 1).toString()];
      if (active_indexes == null) {
        active_indexes = (function() {
          var j, len, ref, results;
          ref = this.points;
          results = [];
          for (index = j = 0, len = ref.length; j < len; index = ++j) {
            point = ref[index];
            results.push(index);
          }
          return results;
        }).call(this);
      }
      return active_indexes;
    };

    return ReviewTracker;

  })();
  return new ReviewTracker();
});

'use strict';
app.factory('reviewedSkillBuilder', function() {
  var ReviewedSkillBuilder;
  ReviewedSkillBuilder = (function() {
    function ReviewedSkillBuilder() {}

    ReviewedSkillBuilder.prototype.build = function(points) {
      var i, j, k, len, len1, len2, point, points_groupped_by_skill, points_with_reviewed_skill, ref, reviewed_skill;
      points_with_reviewed_skill = [];
      for (i = 0, len = points.length; i < len; i++) {
        point = points[i];
        if ((point.reviewed_skill != null) && point.reviewed_skill) {
          points_with_reviewed_skill.push(point);
          if (point.reviewed_skill === 'spelling' && ((point.is_private != null) && point.is_private) && (point.main_example != null)) {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'dictating'));
          }
        } else {
          points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'spelling'));
          points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'pronouncing'));
          if (point.is_valid) {
            if (point.question != null) {
              points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'grammar'));
            }
            if (point.main_example != null) {
              points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'translating'));
            }
          }
        }
      }
      points_groupped_by_skill = [];
      ref = ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening'];
      for (j = 0, len1 = ref.length; j < len1; j++) {
        reviewed_skill = ref[j];
        for (k = 0, len2 = points_with_reviewed_skill.length; k < len2; k++) {
          point = points_with_reviewed_skill[k];
          if (point.reviewed_skill === reviewed_skill) {
            points_groupped_by_skill.push(point);
          }
        }
      }
      return points_groupped_by_skill;
    };

    ReviewedSkillBuilder.prototype.build_for_lesson_preview = function(points, skills_to_build) {
      var i, j, k, l, len, len1, len2, len3, point, points_groupped_by_skill, points_with_reviewed_skill, ref, reviewed_skill, skill;
      if (skills_to_build === 'all') {
        skills_to_build = ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening'];
      } else {
        skills_to_build = (function() {
          var i, len, ref, results;
          ref = skills_to_build.split(',');
          results = [];
          for (i = 0, len = ref.length; i < len; i++) {
            skill = ref[i];
            results.push(skill.replace(/^ +/).replace(/ $/));
          }
          return results;
        })();
      }
      points_with_reviewed_skill = [];
      for (i = 0, len = points.length; i < len; i++) {
        point = points[i];
        for (j = 0, len1 = skills_to_build.length; j < len1; j++) {
          skill = skills_to_build[j];
          if (skill === 'spelling') {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'spelling'));
          }
          if (skill === 'pronouncing') {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'pronouncing'));
          }
          if (skill === 'dictating') {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'dictating'));
          }
          if (skill === 'grammar' && (point.question != null)) {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'grammar'));
          }
          if (skill === 'translating' && (point.main_example != null)) {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'translating'));
          }
          if (skill === 'speaking' && (point.main_example != null)) {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'speaking'));
          }
          if (skill === 'listening' && (point.main_example != null)) {
            points_with_reviewed_skill.push(this.clone_point_for_skill(point, 'listening'));
          }
        }
      }
      points_groupped_by_skill = [];
      ref = ['spelling', 'pronouncing', 'dictating', 'grammar', 'translating', 'speaking', 'listening'];
      for (k = 0, len2 = ref.length; k < len2; k++) {
        reviewed_skill = ref[k];
        for (l = 0, len3 = points_with_reviewed_skill.length; l < len3; l++) {
          point = points_with_reviewed_skill[l];
          if (point.reviewed_skill === reviewed_skill) {
            points_groupped_by_skill.push(point);
          }
        }
      }
      return points_groupped_by_skill;
    };

    ReviewedSkillBuilder.prototype.clone_point_for_skill = function(point, skill) {
      point = JSON.parse(JSON.stringify(point));
      point.reviewed_skill = skill;
      return point;
    };

    return ReviewedSkillBuilder;

  })();
  return new ReviewedSkillBuilder();
});

app.factory('serverLogger', [
  '$injector', function($injector) {
    var $location, ServerLogger, deviceDetector, httpApi;
    httpApi = $injector.get('httpApi');
    deviceDetector = $injector.get('deviceDetector');
    $location = $injector.get('$location');
    ServerLogger = (function() {
      function ServerLogger() {}

      ServerLogger.prototype.last_content = '';

      ServerLogger.prototype.log = function(content) {
        var device_info;
        device_info = "URL: " + $location.url();
        device_info += " | Device: " + deviceDetector.device;
        device_info += " | OS: " + deviceDetector.os;
        device_info += " | OS Version: " + deviceDetector.os_version;
        device_info += " | Browser: " + deviceDetector.browser;
        device_info += " | Browser Version: " + deviceDetector.browser_version;
        if (content !== this.last_content) {
          this.last_content = content;
          httpApi.post("app_logs", {
            content: content,
            type: 'Javascript',
            device: device_info
          }, {
            ignore_response_error_interceptor: true
          });
        }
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
  '$rootScope', 'Upload', 'Constants', function($rootScope, Upload, Constants) {
    var Uploader;
    Uploader = (function() {
      function Uploader() {}

      Uploader.prototype.upload = function(config) {
        config.url = Constants.api_endpoint + config.url;
        if ($rootScope.current_user != null) {
          config.headers = {
            'AUTH_USER_ID': $rootScope.current_user.id,
            'AUTH_TOKEN': $rootScope.current_user.auth_token
          };
        }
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
