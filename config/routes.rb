Rails.application.routes.draw do
  # Returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "calculators#show"
  get "about" => "pages#about"
  get "contact" => "contact_questions#new"
  post "contact" => "contact_questions#create"
  get "privacy" => "pages#privacy"
  get "terms" => "pages#terms"

  namespace :admin do
    get "contact-us/questions" => "contact_questions#index", as: :contact_questions
  end
end
