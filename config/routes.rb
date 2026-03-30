Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # US6: Authentication
      post "auth/login", to: "auth#login"

      # US1, US12: Lab directory
      resources :laboratories, only: [ :index, :show, :create, :update ]
      resources :lab_tests,    only: [ :index, :show ]

      # Doctors (US6: role-based)
      resources :doctors, only: [ :index, :show, :create ]

      # US2, US3, US8, US10, US11, US13: Orders
      resources :lab_orders, only: [ :index, :show, :create, :update ] do
        member do
          post :transmit          # US3
          post :cancel            # US10
          post :retry_transmission # US11
          get  :status            # US8
        end
      end

      # US4, US5, US9, US14: Results
      resources :lab_results, only: [ :index, :show ] do
        member do
          post :acknowledge       # US9
          get  :export            # US14
        end
        collection do
          post :inbound           # US4, US5
        end
      end

      # US6: Audit logs (admin only)
      resources :audit_logs,       only: [ :index ]
      resources :unmatched_results, only: [ :index, :show, :update ]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
