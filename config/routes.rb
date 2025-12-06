Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "pages#home"

  # Design system preview
  get "design_system", to: "pages#design_system"

  # Main navigation routes (per UX_DESIGN.md)
  get "programs", to: "programs#index", as: :programs
  get "stats", to: "stats#index", as: :stats
  get "profile", to: "profile#index", as: :profile

  # Workout logging routes
  get "log", to: "workout_logs#new", as: :new_workout_log
  get "log/active", to: "workout_logs#active", as: :active_workout
  get "log/complete", to: "workout_logs#complete", as: :complete_workout
  resources :workout_logs, path: "workouts", only: [:create, :show, :update]
end


