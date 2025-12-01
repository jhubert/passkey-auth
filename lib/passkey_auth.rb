# frozen_string_literal: true

require_relative "passkey_auth/version"
require_relative "passkey_auth/engine"
require_relative "passkey_auth/concerns/authenticatable"

module PasskeyAuth
  class Error < StandardError; end

  # Configuration
  mattr_accessor :user_model_name, default: "User"
  mattr_accessor :session_timeout, default: 30.days
  mattr_accessor :magic_link_expiration, default: 10.minutes
  mattr_accessor :magic_link_rate_limit, default: 1.minute
  mattr_accessor :webauthn_origin
  mattr_accessor :webauthn_rp_name, default: "PasskeyAuth"

  # Hooks - allow apps to add custom behavior
  mattr_accessor :on_login, default: nil
  mattr_accessor :on_logout, default: nil
  mattr_accessor :on_magic_link_requested, default: nil
  mattr_accessor :on_passkey_created, default: nil

  def self.setup
    yield self
  end

  def self.user_class
    user_model_name.constantize
  end
end
