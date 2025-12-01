# PasskeyAuth

A Rails engine that provides passwordless authentication using WebAuthn passkeys and magic links with email verification codes. Simple, secure, and user-friendly authentication for modern Rails applications.

## Features

- **Passwordless Authentication**: No passwords to remember or manage
- **WebAuthn/Passkey Support**: Modern biometric and hardware-key authentication
- **Magic Links**: Email-based authentication with short verification codes
- **Session Management**: Track user sessions with device information
- **Rate Limiting**: Built-in protection against abuse
- **Customizable Hooks**: Add your own behavior to authentication events
- **I18n Support**: Fully internationalized with English translations included
- **Rails 7+ Compatible**: Works with modern Rails applications

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'passkey_auth'
```

And then execute:

```bash
bundle install
```

Or install it yourself as:

```bash
gem install passkey_auth
```

## Setup

### 1. Run the installer

```bash
rails generate passkey_auth:install
```

This will:
- Create necessary migrations
- Add an initializer at `config/initializers/passkey_auth.rb`
- Mount the engine routes

### 2. Add to your User model

```ruby
class User < ApplicationRecord
  include PasskeyAuth::Concerns::Authenticatable
end
```

### 3. Add to your ApplicationController

```ruby
class ApplicationController < ActionController::Base
  include PasskeyAuth::Authentication
end
```

### 4. Run migrations

```bash
rails db:migrate
```

## Usage

### Basic Authentication

PasskeyAuth automatically protects all controllers that inherit from `ApplicationController`. To allow unauthenticated access to specific actions:

```ruby
class PublicController < ApplicationController
  allow_unauthenticated_access
end
```

Or for specific actions:

```ruby
class ArticlesController < ApplicationController
  allow_unauthenticated_access only: [:index, :show]
end
```

### Accessing Current User

```ruby
class DashboardController < ApplicationController
  def index
    @user = current_user
  end
end
```

### Magic Links

Users can sign in by requesting a magic link:

1. Navigate to `/auth/session/new`
2. Enter email address
3. Receive email with magic link and short code
4. Click link or enter code to authenticate

### Passkeys (WebAuthn)

To enable passkey authentication, you'll need to:

1. Set up WebAuthn credentials in your user's profile
2. Configure the WebAuthn origin in the initializer:

```ruby
PasskeyAuth.setup do |config|
  config.webauthn_origin = ENV.fetch("WEBAUTHN_ORIGIN", "http://localhost:3000")
  config.webauthn_rp_name = "Your App Name"
end
```

## Configuration

Edit `config/initializers/passkey_auth.rb`:

```ruby
PasskeyAuth.setup do |config|
  # User model (default: "User")
  config.user_model_name = "User"

  # Session timeout (default: 30.days)
  config.session_timeout = 30.days

  # Magic link expiration (default: 10.minutes)
  config.magic_link_expiration = 10.minutes

  # Rate limit for magic links (default: 1.minute)
  config.magic_link_rate_limit = 1.minute

  # WebAuthn settings
  config.webauthn_origin = ENV.fetch("WEBAUTHN_ORIGIN")
  config.webauthn_rp_name = "Your App"
end
```

### Hooks

Add custom behavior to authentication events:

```ruby
PasskeyAuth.setup do |config|
  config.on_login = ->(user, session) {
    # Track login with your analytics service
    Analytics.track(user_id: user.id, event: 'login')
  }

  config.on_logout = ->(user, session) {
    # Custom logout behavior
  }

  config.on_magic_link_requested = ->(user, magic_link) {
    # Track magic link requests
  }

  config.on_passkey_created = ->(user, credential) {
    # Track passkey creation
  }
end
```

## Customization

### Views

Override any view by creating a file at the corresponding path in your app:

```
app/views/passkey_auth/sessions/new.html.erb
app/views/passkey_auth/magic_links/new.html.erb
app/views/passkey_auth/magic_links/verify_code.html.erb
```

### Mailers

Override the magic link email template:

```
app/views/passkey_auth/magic_link_mailer/login_link.html.erb
```

### Routes

The engine is mounted at `/auth` by default. Change this in `config/routes.rb`:

```ruby
mount PasskeyAuth::Engine => "/authentication"
```

## Security Considerations

- Magic links expire after 10 minutes by default
- Magic links can only be used once
- Rate limiting prevents abuse (1 request per minute by default)
- Sessions track IP address and user agent
- WebAuthn credentials use public key cryptography
- All sensitive operations use database transactions

## Requirements

- Ruby >= 3.2
- Rails >= 7.0
- PostgreSQL (for UUID support) or MySQL/SQLite with modifications

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/[USERNAME]/passkey_auth. This project is intended to be a safe, welcoming space for collaboration, and contributors are expected to adhere to the [code of conduct](https://github.com/[USERNAME]/passkey_auth/blob/main/CODE_OF_CONDUCT.md).

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Code of Conduct

Everyone interacting in the PasskeyAuth project's codebases, issue trackers, chat rooms and mailing lists is expected to follow the [code of conduct](https://github.com/[USERNAME]/passkey_auth/blob/main/CODE_OF_CONDUCT.md).
