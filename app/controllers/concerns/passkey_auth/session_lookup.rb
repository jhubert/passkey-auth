# frozen_string_literal: true

module PasskeyAuth
  module SessionLookup
    def find_session_by_cookie
      if token = cookies.signed[:passkey_auth_session_token]
        PasskeyAuth::Session.find_by(token: token)
      end
    end
  end
end
