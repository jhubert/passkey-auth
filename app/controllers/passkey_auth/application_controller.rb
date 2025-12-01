# frozen_string_literal: true

module PasskeyAuth
  class ApplicationController < ::ApplicationController
    private

    # Override after_authentication_url to work in engine context
    # The main app's Authentication concern calls root_url which doesn't exist here
    def after_authentication_url
      session.delete(:return_to_after_authenticating) || main_app.root_url
    end
  end
end
