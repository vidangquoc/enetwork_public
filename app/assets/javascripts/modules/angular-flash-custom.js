/**! 
 * @license angular-flash v0.1.14
 * Copyright (c) 2013 William L. Bunselmeyer. https://github.com/wmluke/angular-flash
 * License: MIT
 */
/* global angular */

(function () {
    'use strict';

    var subscriberCount = 0;
    var dismissSubscriberCount = 0;

    var Flash = function (options) {
        var _options = angular.extend({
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

        var _self = this;
        var _success, _success_next;
        var _info, _info_next;
        var _warn, _warn_next;
        var _error, _error_next;
        var _type;
        var _next = false;
        
        function _notify(type, message) {
            angular.forEach(_options.subscribers, function (subscriber) {
                var matchesType = !subscriber.type || subscriber.type === type;
                var matchesId = (!_options.id && !subscriber.id) || subscriber.id === _options.id;
                if (matchesType && matchesId) {
                    subscriber.cb(message, type);
                }
            });
        }

        this.clean = function () {
            _success = null;
            _info = null;
            _warn = null;
            _error = null;
            _type = null;
        };
        
        this.apply_nexts = function(){
            if (_success_next != null) {
                _self.success = _success_next
                _success_next = null
            }
            if (_info_next != null) {
                _self.info = _info_next
                _info_next = null
            }
            if (_warn_next != null) {
                _self.warn = _warn_next
                _warn_next = null
            }
            if (_error_next != null) {
                _self.error = _error_next
                _error_next = null
            }
        }
        
        this.subscribe_dismiss = function(subscriber, id){
            dismissSubscriberCount += 1;
            _options.dismissSubscribers[dismissSubscriberCount] = {
                cb: subscriber,
                id: id
            };
            return dismissSubscriberCount;
        }
        
        this.unsubscribe_dismiss = function (handle) {
            delete _options.dismissSubscribers[handle];
        };

        this.subscribe = function (subscriber, type, id) {
            subscriberCount += 1;
            _options.subscribers[subscriberCount] = {
                cb: subscriber,
                type: type,
                id: id
            };
            return subscriberCount;
        };

        this.unsubscribe = function (handle) {
            delete _options.subscribers[handle];
        };

        this.to = function (id) {
            var options = angular.copy(_options);
            options.id = id;
            return new Flash(options);
        };
        
        this.dismiss = function(id){
            angular.forEach(_options.dismissSubscribers, function (subscriber) {
                var matchesId = (!_options.id && !subscriber.id) || subscriber.id === _options.id || id == ":all";
                if (matchesId) {
                    subscriber.cb();
                }
            });
            
        }
        
        Object.defineProperty(this, 'next', {
            get: function () {
                _next = true;
                return _self;
            }
        });

        Object.defineProperty(this, 'success', {
            get: function () {
                return _success;
            },
            set: function (message) {
                if (_next) {
                    _success_next = message;
                    _next = false;
                }else{
                    _success = message;
                    _type = 'success';
                    _notify(_type, message);
                }
            }
        });

        Object.defineProperty(this, 'info', {
            get: function () {
                return _info;
            },
            set: function (message) {
                if (_next) {
                    _info_next = message;
                    _next = false;
                }else{
                    _info = message;
                    _type = 'info';
                    _notify(_type, message);
                }
            }
        });

        Object.defineProperty(this, 'warn', {
            get: function () {
                return _warn;
            },
            set: function (message) {
                if (_next) {
                    _warn_next = message;
                    _next = false;
                }else{
                    _warn = message;
                    _type = 'warn';
                    _notify(_type, message);
                }
            }
        });

        Object.defineProperty(this, 'error', {
            get: function () {
                return _error;
            },
            set: function (message) {
                if (_next) {
                    _error_next = message;
                    _next = false;
                }else{
                    _error = message;
                    _type = 'error';
                    _notify(_type, message);
                }
            }
        });

        Object.defineProperty(this, 'type', {
            get: function () {
                return _type;
            }
        });

        Object.defineProperty(this, 'message', {
            get: function () {
                return _type ? _self[_type] : null;
            }
        });

        Object.defineProperty(this, 'classnames', {
            get: function () {
                return _options.classnames;
            }
        });

        Object.defineProperty(this, 'id', {
            get: function () {
                return _options.id;
            }
        });
    };

    angular.module('angular-flash.service', [])
        .provider('flash', function () {
            var _self = this;
            this.errorClassnames = ['alert-error'];
            this.warnClassnames = ['alert-warn'];
            this.infoClassnames = ['alert-info'];
            this.successClassnames = ['alert-success'];

            this.$get = function () {
                return new Flash({
                    classnames: {
                        error: _self.errorClassnames,
                        warn: _self.warnClassnames,
                        info: _self.infoClassnames,
                        success: _self.successClassnames
                    }
                });
            };
        })
        .run(['$rootScope','flash', function($rootScope, flash){
            $rootScope.$on("$routeChangeSuccess", function(){
                flash.error = ""
                flash.success = ""
                flash.info = ""
                flash.apply_nexts()
            })
        }])

}());

/* global angular */

(function () {
    'use strict';

    function isBlank(str) {
        if (str === null || str === undefined) {
            str = '';
        }
        return (/^\s*$/).test(str);
    }

    function flashAlertDirective(flash, $timeout) {
        return {
            scope: true,
            link: function ($scope, element, attr) {
                var timeoutHandle, subscribeHandle, dismissSubscribeHandle;

                $scope.flash = {};

                $scope.hide = function () {
                    removeAlertClasses();
                    if (!isBlank(attr.activeClass)) {
                        element.removeClass(attr.activeClass);
                        element.hide();
                    }
                };

                $scope.$on('$destroy', function () {
                    flash.clean();
                    flash.unsubscribe(subscribeHandle);
                    flash.unsubscribe_dismiss(dismissSubscribeHandle)
                });

                function removeAlertClasses() {
                    var classnames = [].concat(flash.classnames.error, flash.classnames.warn, flash.classnames.info, flash.classnames.success);
                    angular.forEach(classnames, function (clazz) {
                        element.removeClass(clazz);
                    });
                }

                function show(message, type) {
                    if (timeoutHandle) {
                        $timeout.cancel(timeoutHandle);
                    }

                    $scope.flash.type = type;
                    $scope.flash.message = message;
                    removeAlertClasses();
                    angular.forEach(flash.classnames[type], function (clazz) {
                        element.addClass(clazz);
                    });

                    if (!isBlank(attr.activeClass)) {
                        element.addClass(attr.activeClass);
                    }
                    
                    element.show();

                    if (!message) {
                        $scope.hide();
                        return;
                    }

                    var delay = Number(attr.duration || 5000);
                    if (delay > 0) {
                        timeoutHandle = $timeout($scope.hide, delay);
                    }
                }

                subscribeHandle = flash.subscribe(show, attr.flashAlert, attr.id);
                
                dismissSubscribeHandle = flash.subscribe_dismiss($scope.hide, attr.id)

                /**
                 * Fixes timing issues: display the last flash message sent before this directive subscribed.
                 */

                if (attr.flashAlert && flash[attr.flashAlert]) {
                    show(flash[attr.flashAlert], attr.flashAlert);
                }

                if (!attr.flashAlert && flash.message) {
                    show(flash.message, flash.type);
                }

            }
        };
    }

    angular.module('angular-flash.flash-alert-directive', ['angular-flash.service'])
        .directive('flashAlert', ['flash', '$timeout', flashAlertDirective]);

}());
