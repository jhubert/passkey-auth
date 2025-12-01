# frozen_string_literal: true

require_relative "lib/passkey_auth/version"

Gem::Specification.new do |spec|
  spec.name = "passkey_auth"
  spec.version = PasskeyAuth::VERSION
  spec.authors = ["Jeremy Baker"]
  spec.email = ["jhubert@gmail.com"]

  spec.summary = "Passwordless authentication for Rails using passkeys and magic links"
  spec.description = "A Rails engine that provides passwordless authentication using WebAuthn passkeys and magic links with email codes. Includes session management, rate limiting, and customizable hooks."
  spec.homepage = "https://github.com/jhubert/passkey_auth"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/jhubert/passkey_auth"
  spec.metadata["changelog_uri"] = "https://github.com/jhubert/passkey_auth/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Rails dependencies
  spec.add_dependency "rails", ">= 7.0"
  spec.add_dependency "webauthn", "~> 3.0"

  # Development dependencies
  spec.add_development_dependency "sqlite3"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
