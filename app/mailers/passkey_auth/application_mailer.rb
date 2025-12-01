# frozen_string_literal: true

module PasskeyAuth
  class ApplicationMailer < ActionMailer::Base
    default from: "noreply@example.com"
    layout "mailer"
  end
end
