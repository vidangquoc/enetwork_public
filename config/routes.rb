Enetwork::Application.routes.draw do
                
  get "compliments/one"
  root :to => 'pages#home'      
  resources :friend_ships, only: [:create, :destroy]
  resources :users, only: [:create]
  resources :user_points, only: [:update] do
    match :review, on: :collection, via: [:get, :post]
  end
  resources :sessions, only: [:new, :create, :destroy]
  resources :invitations, only: [:new, :create] do
    get :test_layout_for_new, on: :collection
  end
  resources :lessons, only:[:index, :show]  
  resources :points, only: [] do
    get :example, on: :member
  end
  resources :sounds, only: [:show]  
  resources :logs, only: :create
  resources :articles
    
  get 'about_us' => 'pages#about_us'
  match 'points_review' =>  'user_points#review', via: [:get, :post]
  post 'process_review' => 'user_points#process_review'  
  get 'remind_confirmation' => "pages#remind_confirmation"
  get 'signin' => 'sessions#new'
  get 'confirm_registration' => "users#confirm_registration"
  get 'invite' => 'invitations#start'
  match 'direct_invite' => 'invitations#direct_invite', via: [:get, :post]
  match '/contacts/:importer/callback' => 'invitations#new', :as => :contacts_callback, via: [:get, :post]
  match 'signout' => 'sessions#destroy', via: [:put, :get]
  get 'signup' => 'users#new'
  get 'basic_information' => 'users#basic_information'
  match 'update_basic_information' => 'users#update_basic_information', via: [:put, :patch]
  match 'upload_image_of_beloved' => 'users#upload_image_of_beloved', via: [:get, :put, :patch]
  match 'crop_image_of_beloved' => 'users#crop_image_of_beloved', via: [:put, :patch]
  
  get 'pre_test' => 'taken_tests#pre_test'
  get 'test' => 'taken_tests#test'
  patch 'submit_test' => 'taken_tests#submit'
  
  get 'clear_session_data' => 'sessions#clear_data'
  
end
