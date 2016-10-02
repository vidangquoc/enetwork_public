Enetwork::Application.routes.draw do
  
  namespace :api, defaults: {format: 'json'} do
    
    scope module: :v1000, constraints: ApiConstraints.new(version: 1000, default: true) do
      resources :sessions, only: [:create, :destroy] do
        post :create_anonymous, on: :collection
        post :authenticate_by_token, on: :collection
      end
      resources :users, only: [:create, :show] do
        collection do
          put :update_profile
          put :recover_password
          get :friends
          post :add_point_to_bag
          put :deactivate_point_in_bag
        end
      end
      resources :user_actions, only: [] do
        put :update_teaser
      end
      get 'sounds/:id/:version' => 'sounds#show' , as: :sound
      resources :reviews, only: [] do
        collection do
          get :init_review
          post :process_review
          match :load_points_being_reivewed, via: [:post, :get]
          get :load_points_of_lesson_for_previewing
        end
      end
      resources :points, only: [:index, :create, :edit, :update, :destroy] do
        get :types, on: :collection
      end
      resources :app_logs, only: :create
      resources :friend_teasers, only: :index
      resources :device_keys, only: [:create]
      resources :lessons, only: :show
      resources :user_ui_actions, only: :create
    end
    
  end
  
  root :to => "main#index"
  get "html_convert" => "main#html_convert"
  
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
    post :create_anonymous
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
  resources :points, only: [:create, :edit, :update, :index, :destroy] do
    get :types, on: :collection
  end
  resources :logs, only: :create do
    post :log_javascript_error, on: :collection
  end
  resources :user_actions, only: [] do
    post :update_teaser
  end
  resources :reviews, only: [] do
    collection do
      get :init_review
      post :process_review
      match :load_points_being_reivewed, via: [:post, :get]
      get :load_points_of_lesson_for_previewing
    end
  end
  resources :friend_teasers, only: [:index]
  resources :device_keys, only: [:create]
    
  #match '/contacts/:importer/callback' => 'invitations#importer_callback', :as => :contacts_callback, via: [:get, :post]
  #match '/contacts/failure' => 'invitations#get_contacts_fail', as: :get_contacts_failure, via: [:get, :post]
  get 'sounds/:id/:version' => 'sounds#show' , as: :sound
  
  if Rails.env.development?
    mount MailPreview => 'mail_view'
  end
  
end
