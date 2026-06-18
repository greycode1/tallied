Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

  resource :organization, only: [ :new, :create, :edit, :update ]

  root "dashboard#show"

  resources :accounts
  resources :transactions, only: [ :index, :show, :new, :create ]
  resources :categories, except: [ :show, :destroy ]
  resources :contacts
  resources :invoices do
    member do
      post :mark_paid
    end
  end
  resources :expenses do
    member do
      post :approve
      post :mark_paid
    end
  end

  get "reports/profit_and_loss", to: "reports#profit_and_loss", as: :profit_and_loss_report

  get "up" => "rails/health#show", as: :rails_health_check
end
