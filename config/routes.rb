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
    resources :credentials, only: %i[index create destroy]
    resources :authentications, only: %i[index create]
  end
end
