# frozen_string_literal: true

module PasskeyAuth
  class MagicLinksController < PasskeyAuth::ApplicationController
    # Expects Rails Authentication concern to provide:
    # - allow_unauthenticated_access
    # - start_new_session_for(user)
    # - after_authentication_url
    # - new_session_path (for error redirects)

    allow_unauthenticated_access

    def new
      @email = params[:email]
    end

    def create
      email = params[:email]&.downcase&.strip
      user = PasskeyAuth.user_class.find_by(email: email)

      if user
        result = user.send_magic_link!
      else
        result = { success: false, error: "user_not_found" }
      end

      if result[:success]
        session[:passkey_auth_magic_link_email] = email
        redirect_to verify_code_magic_links_path
      else
        handle_error(result[:error])
      end
    end

    def show
      link = MagicLink.consume_by_token(params[:token], ip: request.ip, user_agent: request.user_agent)

      if link
        user = link.user

        # Clear any previous session values
        if current_user && current_user.id != user.id
          reset_session
        end

        # Log the user in
        start_new_session_for(user)

        # If user has no passkeys, suggest setting one up after login
        if user.webauthn_credentials.none?
          session[:suggest_passkey_setup] = true
          redirect_to after_authentication_url, notice: I18n.t("passkey_auth.magic_links.success_with_passkey_prompt")
        else
          redirect_to after_authentication_url, notice: I18n.t("passkey_auth.magic_links.success")
        end
      else
        redirect_to new_session_path, alert: error_message(link)
      end
    end

    def verify_code
      @email = session[:passkey_auth_magic_link_email]
      redirect_to new_magic_link_path if @email.blank?
    end

    def verify_with_code
      email = params[:email]&.downcase&.strip
      short_code = MagicLink::ShortCode.clean(params[:code])

      link = MagicLink.consume_by_email_and_code(email, short_code, ip: request.ip, user_agent: request.user_agent)

      if link
        user = link.user

        # Clear the session email
        session.delete(:passkey_auth_magic_link_email)

        # Log the user in
        start_new_session_for(user)

        # If user has no passkeys, suggest setting one up after login
        if user.webauthn_credentials.none?
          session[:suggest_passkey_setup] = true
          redirect_to after_authentication_url, notice: I18n.t("passkey_auth.magic_links.success_with_passkey_prompt")
        else
          redirect_to after_authentication_url, notice: I18n.t("passkey_auth.magic_links.success")
        end
      else
        flash.now[:alert] = error_message(link)
        @email = email
        render :verify_code, status: :unprocessable_content
      end
    end

    private

    def handle_error(error)
      case error
      when "rate_limited"
        redirect_to new_session_path, alert: I18n.t("passkey_auth.magic_links.errors.rate_limited")
      when "user_not_found"
        redirect_to new_session_path, alert: I18n.t("passkey_auth.magic_links.errors.user_not_found")
      else
        redirect_to new_session_path, alert: I18n.t("passkey_auth.magic_links.errors.send_failed")
      end
    end

    def error_message(link)
      if link.nil?
        I18n.t("passkey_auth.magic_links.errors.invalid_code")
      elsif link.expired?
        I18n.t("passkey_auth.magic_links.errors.expired")
      elsif link.used?
        I18n.t("passkey_auth.magic_links.errors.already_used")
      else
        I18n.t("passkey_auth.magic_links.errors.generic")
      end
    end
  end
end
