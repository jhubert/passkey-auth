# frozen_string_literal: true

require "rails/engine"
require "webauthn"

module PasskeyAuth
  class Engine < ::Rails::Engine
    isolate_namespace PasskeyAuth

    config.generators do |g|
      g.test_framework :minitest
      g.fixture_replacement :minitest
    end

    initializer "passkey_auth.set_configs" do
      # Set WebAuthn configuration based on Rails environment
      PasskeyAuth.webauthn_origin ||= begin
        if Rails.env.production?
          ENV.fetch("WEBAUTHN_ORIGIN", "https://example.com")
        else
          "http://localhost:3000"
        end
      end

      # Configure WebAuthn gem
      WebAuthn.configure do |config|
        config.origin = PasskeyAuth.webauthn_origin
        config.rp_name = PasskeyAuth.webauthn_rp_name
      end
    end
  end
end
