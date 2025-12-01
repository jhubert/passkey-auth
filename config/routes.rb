# frozen_string_literal: true

PasskeyAuth::Engine.routes.draw do
  resource :session, only: %i[new show create destroy]

  resources :magic_links, only: %i[new create] do
    collection do
      get :verify_code
      post :verify_with_code
    end
  end

  get "magic_links/:token", to: "magic_links#show", as: :verify_magic_link

  namespace :webauthn do
    resources :credentials, only: %i[index create destroy] do
      collection do
        resource :challenge, only: %i[create], module: :credentials, as: :credentials_challenge
      end
    end

    resources :authentications, only: %i[index create] do
      collection do
        resource :challenge, only: %i[create], module: :authentications, as: :authentications_challenge
      end
    end
  end
end
