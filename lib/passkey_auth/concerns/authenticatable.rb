# frozen_string_literal: true

module PasskeyAuth
  module Concerns
    module Authenticatable
      extend ActiveSupport::Concern

      class AuthenticationError < StandardError; end

      included do
        has_many :passkey_auth_sessions, class_name: "PasskeyAuth::Session", foreign_key: :user_id, dependent: :delete_all
        has_many :passkey_auth_magic_links, class_name: "PasskeyAuth::MagicLink", foreign_key: :user_id, dependent: :delete_all
        has_many :passkey_auth_webauthn_credentials, class_name: "PasskeyAuth::WebauthnCredential", foreign_key: :user_id, dependent: :delete_all

        # For convenience, also alias without the passkey_auth_ prefix
        alias_method :sessions, :passkey_auth_sessions
        alias_method :magic_links, :passkey_auth_magic_links
        alias_method :webauthn_credentials, :passkey_auth_webauthn_credentials

        validates :webauthn_id, uniqueness: true, allow_blank: true
      end

      # Magic link authentication methods
      def can_request_magic_link?
        return true if magic_link_sent_at.nil?

        # Rate limit based on configuration
        magic_link_sent_at < PasskeyAuth.magic_link_rate_limit.ago
      end

      def create_magic_link!(purpose: "login")
        return nil unless can_request_magic_link?

        transaction do
          # Expire any existing active magic links
          magic_links.active.update_all(used_at: Time.current)

          # Create new magic link
          magic_link = magic_links.create!(purpose: purpose)

          # Update rate limiting timestamp
          update!(magic_link_sent_at: Time.current)

          magic_link
        end
      end

      def send_magic_link!
        unless can_request_magic_link?
          return { success: false, error: "rate_limited" }
        end

        magic_link = create_magic_link!

        if magic_link
          PasskeyAuth::MagicLinkMailer.login_link(magic_link).deliver_later

          # Call hook if configured
          PasskeyAuth.on_magic_link_requested&.call(self, magic_link)

          { success: true, magic_link: magic_link }
        else
          { success: false, error: "creation_failed" }
        end
      rescue StandardError => e
        Rails.logger.error "MagicLink error: #{e.message}"
        { success: false, error: "unexpected_error" }
      end

      def authenticate_with_magic_link(token)
        magic_link = magic_links.active.find_by(token: token)
        return false unless magic_link&.valid_for_use?

        magic_link.use!
      end

      class_methods do
        def authenticate_with_webauthn(credential, challenge)
          # Find the stored credential by external_id
          stored_credential = PasskeyAuth::WebauthnCredential.find_by(external_id: credential.id)

          raise AuthenticationError, "Passkey not registered" unless stored_credential

          # Verify the credential against the stored_credential
          credential.verify(
            challenge,
            public_key: stored_credential.public_key,
            sign_count: stored_credential.sign_count
          )

          # Update the sign count to prevent replay attacks
          stored_credential.update!(sign_count: credential.sign_count)

          # Return the user
          stored_credential.user
        end
      end

      def passwordless?
        webauthn_credentials.exists? || magic_links.active.exists?
      end
    end
  end
end
