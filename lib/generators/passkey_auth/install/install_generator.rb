# frozen_string_literal: true

require "rails/generators"
require "rails/generators/active_record"

module PasskeyAuth
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      desc "Installs PasskeyAuth and generates necessary migrations and initializer"

      def copy_migrations
        migration_template "create_passkey_auth_magic_links.rb.erb",
                          "db/migrate/create_passkey_auth_magic_links.rb",
                          migration_version: migration_version
        migration_template "create_passkey_auth_webauthn_credentials.rb.erb",
                          "db/migrate/create_passkey_auth_webauthn_credentials.rb",
                          migration_version: migration_version
        migration_template "add_passwordless_to_users.rb.erb",
                          "db/migrate/add_passwordless_to_users.rb",
                          migration_version: migration_version
      end

      def create_initializer
        template "initializer.rb", "config/initializers/passkey_auth.rb"
      end

      def add_routes
        route 'mount PasskeyAuth::Engine => "/auth"'
      end

      def copy_javascript_files
        # Copy JavaScript controllers from the gem's app/javascript directory
        source_paths << File.expand_path("../../../../app/javascript", __dir__)
        directory "passkey_auth", "app/javascript/passkey_auth"
      end

      def install_javascript_dependencies
        say "\nInstalling JavaScript dependencies...", :yellow

        if File.exist?("config/importmap.rb")
          append_to_file "config/importmap.rb" do
            <<~RUBY

              # PasskeyAuth dependencies
              pin "@github/webauthn-json", to: "https://ga.jspm.io/npm:@github/webauthn-json@2.1.1/dist/esm/webauthn-json.js"
              pin "@rails/request.js", to: "https://ga.jspm.io/npm:@rails/request.js@0.0.9/src/index.js"
              pin "passkey_auth/controllers", to: "passkey_auth/controllers/index.js"
              pin "passkey_auth/controllers/passkey_authentication_controller"
              pin "passkey_auth/controllers/webauthn_register_controller"
              pin "passkey_auth/controllers/webauthn_auth_controller"
              pin "passkey_auth/lib/passkey"
            RUBY
          end
          say "Added importmap pins for PasskeyAuth", :green
        else
          say "\nWARNING: config/importmap.rb not found.", :yellow
          say "If you're using a different JavaScript bundler (esbuild, webpack, etc.),"
          say "make sure to add @github/webauthn-json as a dependency:", :yellow
          say "\n  npm install @github/webauthn-json\n", :cyan
        end
      end

      def display_post_install_message
        say "\n"
        say "PasskeyAuth installed successfully!", :green
        say "\n"
        say "Next steps:", :yellow
        say "  1. Ensure you have Rails authentication installed (rails generate authentication)"
        say "  2. Add 'include PasskeyAuth::Concerns::Passwordless' to your User model"
        say "  3. Run 'rails db:migrate' to create the necessary tables"
        say "  4. Configure the initializer at config/initializers/passkey_auth.rb"
        say "  5. Register Stimulus controllers in app/javascript/controllers/application.js:"
        say ""
        say "     import { PasskeyAuthenticationController, WebauthnRegisterController, WebauthnAuthController }", :cyan
        say "       from 'passkey_auth/controllers'", :cyan
        say "     application.register('passkey-authentication', PasskeyAuthenticationController)", :cyan
        say "     application.register('webauthn-register', WebauthnRegisterController)", :cyan
        say "     application.register('webauthn-auth', WebauthnAuthController)", :cyan
        say "\n"
        say "PasskeyAuth works alongside Rails' authentication system.", :yellow
        say "Users can authenticate with passwords (Rails) OR passwordless methods (this gem)."
        say "\n"
        say "See the README for more details: https://github.com/jhubert/passkey_auth"
        say "\n"
      end

      private

      def migration_version
        "[#{ActiveRecord::VERSION::STRING.to_f}]"
      end
    end
  end
end
