Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication routes
  namespace :api do
    namespace :v1 do
      scope :auth do
        post 'register', to: 'auth/registrations#create'
        post 'login', to: 'auth/sessions#create'
        post 'logout', to: 'auth/sessions#destroy'
        get 'profile', to: 'auth/profiles#show'
        patch 'profile', to: 'auth/profiles#update'
        patch 'password/change', to: 'auth/passwords#update'
      end

      # Metrics routes
      get 'metrics/current', to: 'metrics#current'
      get 'metrics', to: 'metrics#index'

      # Threshold routes
      resources :thresholds, only: [:index, :create] do
        collection do
          patch '/', to: 'thresholds#update'
        end
      end

      # System Information route
      # System Information route
      get 'system-information', to: 'system_information#show'

      # CPU Allocation routes
      resource :cpu_allocation, only: [:show, :create, :update], controller: 'cpu_allocations'

      # Alert routes
      resources :alerts, only: [:index] do
        collection do
          get 'unresolved'
        end
        member do
          patch 'resolve'
        end
      end
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
