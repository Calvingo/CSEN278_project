Rails.application.routes.draw do
  root "products#index"
  resources :products
  resources :categories
  get "signup", to: "users#new"
  resources :users, only: :create
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  resource :cart, only: [:show, :destroy]
  resources :line_items, only: [:create, :update, :destroy]
  resources :orders, only: [:index, :show, :new, :create]
  get "up" => "rails/health#show", as: :rails_health_check
end
