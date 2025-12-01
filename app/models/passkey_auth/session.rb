# frozen_string_literal: true

module PasskeyAuth
  class Session < ApplicationRecord
    ACTIVITY_REFRESH_RATE = 1.hour

    self.table_name = "passkey_auth_sessions"

    has_secure_token

    belongs_to :user, class_name: PasskeyAuth.user_model_name, foreign_key: :user_id

    scope :inactive, -> { where("last_active_at < ?", PasskeyAuth.session_timeout.ago) }
    scope :distinct_devices, -> { select("DISTINCT ON (user_agent) *").order("user_agent, last_active_at DESC") }

    before_create { self.last_active_at ||= Time.current }

    def self.start!(user_agent:, ip_address:)
      create! user_agent: user_agent, ip_address: ip_address
    end

    def resume(user_agent:, ip_address:)
      if last_active_at.before?(ACTIVITY_REFRESH_RATE.ago)
        update! user_agent: user_agent, ip_address: ip_address, last_active_at: Time.current
      end
    end
  end
end
