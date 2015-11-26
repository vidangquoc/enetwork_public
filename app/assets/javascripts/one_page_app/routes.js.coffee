app.config([ '$routeProvider', ($routeProvider)->
        
    $routeProvider
      .when('/',
        templateUrl: "templates/index.html"
        controller: 'LessonsController'
      ).when('/login',
        templateUrl: "templates/login.html"
        controller: 'LoginCtl'
      ).when('/register',
        templateUrl: "templates/register.html"
        controller: 'RegisterCtl'
      ).when('/confirm_registration',
        templateUrl: "templates/confirm_registration.html"
      )
])