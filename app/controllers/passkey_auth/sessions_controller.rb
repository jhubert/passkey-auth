# frozen_string_literal: true

module PasskeyAuth
  class SessionsController < ApplicationController
    include PasskeyAuth::Authentication

    require_unauthenticated_access only: %i[new create]

    def new
    end

    def show
      redirect_to main_app.root_path
    end

    def destroy
      reset_authentication
      redirect_to main_app.root_path
    end

    private

    def render_rejection(status)
      flash.now[:alert] = I18n.t("passkey_auth.sessions.invalid_credentials")
      render :new, status: status
    end
  end
end
