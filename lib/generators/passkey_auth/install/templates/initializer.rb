# frozen_string_literal: true

PasskeyAuth.setup do |config|
  # The name of your User model (default: "User")
  # config.user_model_name = "User"

  # How long sessions remain active without activity (default: 30.days)
  # config.session_timeout = 30.days

  # How long magic links are valid (default: 10.minutes)
  # config.magic_link_expiration = 10.minutes

  # Rate limit for magic link requests (default: 1.minute)
  # config.magic_link_rate_limit = 1.minute

  # WebAuthn configuration
  # config.webauthn_origin = ENV.fetch("WEBAUTHN_ORIGIN", "http://localhost:3000")
  # config.webauthn_rp_name = "Your App Name"

  # Hooks - add custom behavior to authentication events
  # config.on_login = ->(user, session) { puts "User #{user.id} logged in" }
  # config.on_logout = ->(user, session) { puts "User #{user.id} logged out" }
  # config.on_magic_link_requested = ->(user, magic_link) { puts "Magic link requested for #{user.email}" }
  # config.on_passkey_created = ->(user, credential) { puts "Passkey created for #{user.email}" }
end
