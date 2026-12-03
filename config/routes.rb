Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "home#index"

  resources :challenges, param: :token, only: %i[create show] do
    member do
      patch :complete_scale
      patch :complete_weight_scale
      get :calendar, defaults: { format: :ics }
      get :wallpaper
    end

    resources :daily_logs, only: %i[create]

    if Rails.env.development?
      post :advance_day, to: "debug_days#create"
    end
  end
end