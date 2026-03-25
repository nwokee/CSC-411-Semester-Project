Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      resources :doctors, only: [ :index, :show, :create ]
      resources :laboratories, only: [ :index, :show, :create, :update ]
      resources :lab_tests, only: [ :index, :show ]
      resources :lab_orders, only: [ :index, :show, :create ] do
        member do
          post :transmit
        end
      end
      resources :lab_results, only: [ :index, :show ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
