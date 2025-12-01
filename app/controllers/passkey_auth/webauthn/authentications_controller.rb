# frozen_string_literal: true

module PasskeyAuth
  module Webauthn
    class AuthenticationsController < PasskeyAuth::ApplicationController
      # Expects Rails Authentication concern to provide:
      # - allow_unauthenticated_access
      # - start_new_session_for(user)
      # - after_authentication_url

      allow_unauthenticated_access only: :create

      def index
      end

      def create
        result = authenticate_webauthn

        if result[:success]
          session.delete(:webauthn_authentication_user_id)

          respond_to do |format|
            format.json { render json: result }
            format.html { redirect_to result[:redirect_url], status: :see_other }
          end
        else
          render json: result, status: :unprocessable_content
        end
      end

      private

      def authenticate_webauthn
        webauthn_credential = ::WebAuthn::Credential.from_get(params[:credential])

        # Verify the credential using the conditional challenge
        challenge = session[:webauthn_authentication_challenge]
        unless challenge
          return { error: I18n.t("passkey_auth.webauthn.session_expired") }
        end

        user = PasskeyAuth.user_class.authenticate_with_webauthn(webauthn_credential, challenge)
        start_new_session_for user

        # Return success with redirect URL
        { success: true, redirect_url: after_authentication_url }
      rescue ::WebAuthn::Error => e
        Rails.logger.error "WebAuthn verification failed: #{e.message}"
        { error: I18n.t("passkey_auth.webauthn.authentication_failed") }
      rescue PasskeyAuth::Concerns::Passwordless::AuthenticationError => e
        Rails.logger.error "Webauthn Authentication failed: #{e.message}"
        { error: I18n.t("passkey_auth.webauthn.passkey_not_registered") }
      rescue => e
        Rails.logger.error "Unexpected error during conditional authentication: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
        { error: I18n.t("passkey_auth.webauthn.unexpected_error") }
      ensure
        session.delete(:webauthn_authentication_challenge)
      end
    end
  end
end
