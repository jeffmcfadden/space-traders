Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Player management
  get "players/me", to: "players#me"
  post "players/:id/reset", to: "players#reset"

  # Player ships
  post "player_ships/:id/travel", to: "player_ships#travel"

  # Star systems
  get "star_systems/:name", to: "star_systems#show"

  # Admin namespace
  namespace :admin do
    root to: "home#index"
    resources :celestial_objects, only: [:index]
    get "map", to: "map#show"
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
