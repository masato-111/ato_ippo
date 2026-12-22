Rails.application.routes.draw do
  root "home#index"

  # ログイン（rails g authentication が作るコントローラー用）
  resource :session
  resources :passwords, param: :token
  resource :registration, only: %i[new create]

  resources :opportunities, only: %i[index show new create] do
    resources :entries, only: %i[create]
  end
  resources :entries, only: [] do
    member do
      patch :accept  # 提供者が受け入れる
      patch :attend  # 学生が「参加した」と記録する
    end
  end

  resources :help_requests, only: %i[index show new create] do
    resources :proposals, only: %i[new create]
  end
  resources :proposals, only: [] do
    member do
      patch :accept
      patch :attend
    end
  end

  resource :mypage, only: %i[show]
  resources :reports, only: %i[new create]

  namespace :admin do
    root "dashboards#show"
    patch "reviews/:type/:id", to: "reviews#update", as: :review
    patch "users/:id/verify", to: "users#verify", as: :verify_user
    patch "reports/:id/resolve", to: "reports#resolve", as: :resolve_report
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
