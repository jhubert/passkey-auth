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
        migration_template "create_passkey_auth_sessions.rb.erb",
                          "db/migrate/create_passkey_auth_sessions.rb",
                          migration_version: migration_version
        migration_template "create_passkey_auth_magic_links.rb.erb",
                          "db/migrate/create_passkey_auth_magic_links.rb",
                          migration_version: migration_version
        migration_template "create_passkey_auth_webauthn_credentials.rb.erb",
                          "db/migrate/create_passkey_auth_webauthn_credentials.rb",
                          migration_version: migration_version
        migration_template "add_passkey_auth_to_users.rb.erb",
                          "db/migrate/add_passkey_auth_to_users.rb",
                          migration_version: migration_version
      end

      def create_initializer
        template "initializer.rb", "config/initializers/passkey_auth.rb"
      end

      def add_routes
        route 'mount PasskeyAuth::Engine => "/auth"'
      end

      def display_post_install_message
        say "\n"
        say "PasskeyAuth installed successfully!", :green
        say "\n"
        say "Next steps:", :yellow
        say "  1. Add 'include PasskeyAuth::Concerns::Authenticatable' to your User model"
        say "  2. Run 'rails db:migrate' to create the necessary tables"
        say "  3. Configure the initializer at config/initializers/passkey_auth.rb"
        say "  4. Include PasskeyAuth::Authentication in ApplicationController"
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
