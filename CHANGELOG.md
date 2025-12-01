## [Unreleased]

## [0.1.0] - 2025-11-30

### Initial Release

#### Features
- **Passwordless Authentication**: Magic links with email verification codes and WebAuthn passkeys
- **Session Management**: Secure session tracking with user agent and IP address
- **Rate Limiting**: Built-in rate limiting for magic link requests (configurable)
- **WebAuthn/Passkey Support**: Full passkey authentication with platform authenticators and security keys
- **Customizable Hooks**: Add custom behavior to authentication events (login, logout, magic link requested, passkey created)
- **I18n Support**: Internationalization with English translations included
- **JavaScript Integration**: Stimulus controllers for passkey authentication and registration
- **Rails Engine**: Mountable Rails engine with isolated namespace
- **Installation Generator**: One-command installation with migrations, initializer, and JavaScript setup

#### Components
- **Models**: Session, MagicLink, WebauthnCredential, and Authenticatable concern for User model
- **Controllers**: Sessions, MagicLinks, WebAuthn Credentials/Authentications with challenge endpoints
- **Views**: Minimal, customizable views for login, magic link creation, and code verification
- **Mailers**: Magic link email with both link and verification code
- **JavaScript**: Stimulus controllers for passkey authentication, registration, and auth flows
- **Configuration**: Flexible configuration with sensible defaults

#### Requirements
- Ruby >= 3.2
- Rails >= 7.0
- Hotwire (Turbo + Stimulus)
- @github/webauthn-json (automatically configured via importmap)
