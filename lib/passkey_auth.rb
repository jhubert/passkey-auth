# frozen_string_literal: true

require_relative "passkey_auth/version"
require_relative "passkey_auth/engine"
require_relative "passkey_auth/concerns/passwordless"

module PasskeyAuth
  class Error < StandardError; end

  # Configuration
  mattr_accessor :user_model_name, default: "User"
  mattr_accessor :user_email_attribute, default: :email_address # Rails 8 default
  mattr_accessor :magic_link_expiration, default: 10.minutes
  mattr_accessor :magic_link_rate_limit, default: 1.minute
  mattr_accessor :webauthn_origin
  mattr_accessor :webauthn_rp_name, default: "PasskeyAuth"

  # Hooks - allow apps to add custom behavior
  mattr_accessor :on_magic_link_requested, default: nil
  mattr_accessor :on_passkey_created, default: nil

  def self.setup
    yield self
  end

  def self.user_class
    user_model_name.constantize
  end

  # Helper to get the email attribute value from a user
  def self.user_email(user)
    user.public_send(user_email_attribute)
  end
end
