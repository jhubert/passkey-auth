# frozen_string_literal: true

PasskeyAuth.setup do |config|
  # The name of your User model (default: "User")
  # config.user_model_name = "User"

  # The email attribute on your User model (default: :email_address)
  # Rails 8 uses :email_address by default
  # If your User model uses :email, set this to :email
  # Or use alias_attribute in your User model: alias_attribute :email, :email_address
  # config.user_email_attribute = :email_address

  # How long magic links are valid (default: 10.minutes)
  # config.magic_link_expiration = 10.minutes

  # Rate limit for magic link requests (default: 1.minute)
  # config.magic_link_rate_limit = 1.minute

  # WebAuthn configuration
  # config.webauthn_origin = ENV.fetch("WEBAUTHN_ORIGIN", "http://localhost:3000")
  # config.webauthn_rp_name = "Your App Name"

  # Hooks - add custom behavior to passwordless authentication events
  # config.on_magic_link_requested = ->(user, magic_link) { puts "Magic link requested" }
  # config.on_passkey_created = ->(user, credential) { puts "Passkey created" }
end
