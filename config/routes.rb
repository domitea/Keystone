Rails.application.routes.draw do
  devise_for :users

  root "dashboard#index"

  resources :organizations
  resources :sites
  resources :devices do
    collection do
      post :fetch_all
    end
    member do
      get :live
      get :interfaces_stream, to: "interfaces_stream#stream"
      post :fetch_info
    end
  end
  resources :networks
  resources :links
  resources :credentials
  resources :ip_ranges

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
