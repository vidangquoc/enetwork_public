Enetwork::Application.routes.draw do
  
  #get "syllabuses/index"
  get "one_page/angular"              
  #get "compliments/one"
  #root :to => 'pages#home'
  root :to => "one_page#index"
  resources :syllabuses, only: [:index]
  resources :friend_ships, only: [:create, :destroy]
  resources :users, only: [:new, :create] do
    collection do
      get :friends
      post :confirm_registration
      post :create_one
      post :update_profile
    end
  end
  #resources :points, only: [:update] do
  #  collection do
  #    match :review, via: [:get, :post]
  #    get :make_points_due
  #    get :init_review
  #  end
  #end
  resources :sessions, only: [:new, :create, :destroy] do
    post :create_new, on: :collection
  end
  resources :invitations, only: [] do
    collection do
      get :importer
      get :stored_emails
      post :send_invitations
      post :send_direct_invitations
      get :test_layout_for_new
    end
  end
  resources :lessons, only:[:index, :show]  do
    member do
      get :vocabulary
      get :learn_vocabulary
      get :exercise
    end
    collection do
      get :points
    end
  end
  #resources :points, only: [] do
  #  get :example
  #end
  resources :logs, only: :create do
    post :log_javascript_error, on: :collection
  end
  resources :articles, only: :show
  resources :user_actions, only: [] do
    post :update_teaser
  end
  resources :user_points do
    collection do
      get :init_review
      post :process_review
    end
  end
    
  get 'about_us' => 'pages#about_us'
  #get 'top_friends' => 'pages#top_friends'
  #match 'points_review' =>  'user_points#review', via: [:get, :post]
  #get 'practice' =>  'user_points#review' # a nicer url for points_reivew
  #match 'process_review' => 'user_points#process_review', via: [:get, :post]
  #get 'remind_confirmation' => "pages#remind_confirmation"
  #get 'signin' => 'sessions#new'
  #get 'confirm_registration' => "users#confirm_registration"
  #get 'invite' => 'invitations#start'
  #match 'direct_invite' => 'invitations#direct_invite', via: [:get, :post]
  match '/contacts/:importer/callback' => 'invitations#importer_callback', :as => :contacts_callback, via: [:get, :post]
  match '/contacts/failure' => 'invitations#get_contacts_fail', as: :get_contacts_failure, via: [:get, :post]
  #match 'signout' => 'sessions#destroy', via: [:put, :get, :delete]
  #get 'signup' => 'users#new'
  #get 'basic_information' => 'users#basic_information'
  match 'update_basic_information' => 'users#update_basic_information', via: [:put, :patch]
  match 'upload_image_of_beloved' => 'users#upload_image_of_beloved', via: [:get, :put, :patch]
  match 'crop_image_of_beloved' => 'users#crop_image_of_beloved', via: [:put, :patch]
  match 'upload_and_crop_image_of_beloved' => 'users#upload_and_crop_image_of_beloved', via: [:get, :put, :patch]  
  #match 'test' => 'taken_tests#wizard', via: [:get, :put, :patch, :post]
  get 'sounds/:id/:version' => 'sounds#show' , as: :sound
  
  get 'clear_session_data' => 'sessions#clear_data'
  
  if Rails.env.development?
    mount MailPreview => 'mail_view'
  end
  
end
