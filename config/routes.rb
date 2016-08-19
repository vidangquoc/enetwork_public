Enetwork::Application.routes.draw do
  
  #get "friend_teasers/index"
  #get "compliments/one"
  #root :to => 'pages#home'
  root :to => "main#index"
  #resources :syllabuses, only: [:index]
  #resources :friend_ships, only: [:create, :destroy]
  resources :users, only: [:create, :show] do
    collection do
      get :friends
      post :confirm_registration
      post :update_profile
      post :recover_password
      post :add_point_to_bag
      put :remove_point_from_bag
    end
  end
  resources :sessions, only: [:create, :destroy]
  resources :invitations, only: [] do
    collection do
      get :importer
      get :stored_emails
      post :send_invitations
      post :send_direct_invitations
      get :test_layout_for_new
    end
  end
  #resources :lessons, only:[:index, :show]  do
    #member do
    #  get :vocabulary
    #  get :learn_vocabulary
    #  get :exercise
    #end
    #collection do
    #  get :points
    #end
  #end
  resources :points, only: [:create, :edit, :update, :index, :destroy] do
    get :types, on: :collection
  end
  resources :logs, only: :create do
    post :log_javascript_error, on: :collection
  end
  #resources :articles, only: :show
  resources :user_actions, only: [] do
    post :update_teaser
  end
  resources :reviews, only: [] do
    collection do
      get :init_review
      post :process_review
      match :load_points_being_reivewed, via: [:post, :get]
      match :today_reviewed_skills_exist, via: [:post, :get]
      get :load_points_of_lesson_for_previewing
    end
  end
  resources :friend_teasers, only: [:index]
  resources :device_keys, only: [:create]
    
  get 'about_us' => 'pages#about_us'
  match '/contacts/:importer/callback' => 'invitations#importer_callback', :as => :contacts_callback, via: [:get, :post]
  match '/contacts/failure' => 'invitations#get_contacts_fail', as: :get_contacts_failure, via: [:get, :post]
  match 'update_basic_information' => 'users#update_basic_information', via: [:put, :patch]
  #match 'upload_image_of_beloved' => 'users#upload_image_of_beloved', via: [:get, :put, :patch]
  #match 'crop_image_of_beloved' => 'users#crop_image_of_beloved', via: [:put, :patch]
  #match 'upload_and_crop_image_of_beloved' => 'users#upload_and_crop_image_of_beloved', via: [:get, :put, :patch]  
  #match 'test' => 'taken_tests#wizard', via: [:get, :put, :patch, :post]
  get 'sounds/:id/:version' => 'sounds#show' , as: :sound
  
  get 'clear_session_data' => 'sessions#clear_data'
  
  if Rails.env.development?
    mount MailPreview => 'mail_view'
  end
  
  namespace :api do
    
    resources :users, only: [:create, :show] do
      collection do
        get :friends
        post :confirm_registration
        post :update_profile
        post :recover_password
        post :add_point_to_bag
        put :remove_point_from_bag
      end
    end
    
    resources :sessions, only: [:create, :destroy] do
    end
    
  end
  
end
