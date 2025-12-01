# frozen_string_literal: true

module PasskeyAuth
  module Webauthn
    module Authentications
      class ChallengesController < PasskeyAuth::ApplicationController
        # Expects Rails Authentication concern to provide:
        # - allow_unauthenticated_access

        allow_unauthenticated_access

        before_action :load_user

        def create
          if @user
            # Prepare the needed data for a challenge
            options = ::WebAuthn::Credential.options_for_get(allow: @user.webauthn_credentials.pluck(:external_id))
          else
            # For conditional UI, we create options for authentication without knowing the user ahead of time
            # This allows the browser to prompt with available passkeys
            options = ::WebAuthn::Credential.options_for_get(user_verification: "required")
          end

          # Generate the challenge and save it into the session
          session[:webauthn_authentication_challenge] = options.challenge

          respond_to do |format|
            format.json { render json: options }
          end
        end

        private

        def load_user
          @user = PasskeyAuth.user_class.find_by(id: session[:webauthn_authentication_user_id])
        end
      end
    end
  end
end
