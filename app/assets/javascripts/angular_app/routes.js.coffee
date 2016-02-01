app.config ['$stateProvider', '$urlRouterProvider', ($stateProvider, $urlRouterProvider) ->
  
  $stateProvider
  
  .state('logged',
    abstract: true
    templateUrl: 'layout_logged'
    controller: 'LoggedLayoutCtrl'
    resolve:{
      authenticate: ['gateKeeper', (gateKeeper) ->
        gateKeeper.check()
      ]
    }
  ).state('logged.review'
    url: '/review'
    templateUrl: 'review'
    controller: 'ReviewCtrl'
  ).state('logged.lesson'
    url: '/lessons/:lesson_id'
    templateUrl: "lesson"
    controller: 'LessonShowCtrl'
  ).state('logged.article'
    url: '/articles/:lesson_id'
    templateUrl: "lesson"
    controller: 'LessonShowCtrl'
  ).state('logged.friends'
    url: '/friends'
    templateUrl: "friends"
    controller: 'FriendsCtl'
  ).state('logged.profile'
    url: '/profile'
    templateUrl: "profile"
    controller: 'ProfileCtrl'
  ).state('logged.invite_friends'
    url: '/invite_friends',
    templateUrl: "invite_friends"
    controller: 'InviteFriendsCtrl'
  ).state('logged.invite_friends_directly',
    url: '/invite_friends_directly',
    templateUrl: "invite_friends_directly"
    controller: 'InviteFriendsDirectlyCtrl'
  ).state('logged.invite_friends_confirmation',
    url: '/invite_friends_confirmation',
    templateUrl: "confirm_friend_invitations"
    controller: 'ConfirmFriendInvitationsCtl'
  )
  
  .state('anonymous',
    abstract: true
    templateUrl:'layout_anonymous'
  ).state('anonymous.login'
    url: '/login'
    templateUrl: 'login'
    controller: 'LoginCtrl'
  ).state('anonymous.register',
    url: '/register'
    templateUrl: 'register'
    controller: 'RegisterCtrl'
  ).state('anonymous.about_us',
    url: '/about_us'
    templateUrl: 'about_us'
  )
  
  $urlRouterProvider.otherwise '/review'
  
]