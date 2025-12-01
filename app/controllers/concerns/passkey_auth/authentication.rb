# frozen_string_literal: true

module PasskeyAuth
  module Authentication
    extend ActiveSupport::Concern
    include SessionLookup

    included do
      before_action :require_authentication
      helper_method :authenticated?, :current_user
    end

    class_methods do
      def allow_unauthenticated_access(**options)
        skip_before_action :require_authentication, **options
        before_action :restore_authentication, **options
      end

      def require_unauthenticated_access(**options)
        skip_before_action :require_authentication, **options
        before_action :restore_authentication, :redirect_signed_in_user_to_root, **options
      end
    end

    private

    def authenticated?
      current_user.present?
    end

    def current_user
      @current_user ||= Current.user if defined?(Current)
    end

    def require_authentication
      restore_authentication || request_authentication
    end

    def restore_authentication
      if session = find_session_by_cookie
        resume_session session
      end
    end

    def request_authentication
      session[:passkey_auth_return_to] = request.url
      redirect_to passkey_auth.new_session_path
    end

    def redirect_signed_in_user_to_root
      redirect_to main_app.root_path if authenticated?
    end

    def start_new_session_for(user)
      user.sessions.start!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        authenticated_as session

        # Call hook if configured
        PasskeyAuth.on_login&.call(user, session)
      end
    end

    def resume_session(session)
      session.resume user_agent: request.user_agent, ip_address: request.remote_ip
      authenticated_as session
    end

    def authenticated_as(session)
      Current.user = session.user if defined?(Current)
      cookies.signed.permanent[:passkey_auth_session_token] = { value: session.token, httponly: true, same_site: :lax }
    end

    def post_authenticating_url
      session.delete(:passkey_auth_return_to) || main_app.root_path
    end

    def reset_authentication
      # Call hook if configured
      PasskeyAuth.on_logout&.call(current_user, find_session_by_cookie)

      cookies.delete(:passkey_auth_session_token)
      Current.user = nil if defined?(Current)
    end
  end
end
