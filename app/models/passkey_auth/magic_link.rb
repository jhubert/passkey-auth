# frozen_string_literal: true

module PasskeyAuth
  class MagicLink < ApplicationRecord
    self.table_name = "passkey_auth_magic_links"

    belongs_to :user, class_name: PasskeyAuth.user_model_name, foreign_key: :user_id

    PURPOSES = %w[login recovery email_confirmation].freeze

    has_secure_token :token, length: 32

    validates :expires_at, presence: true
    validates :purpose, inclusion: { in: PURPOSES }

    scope :active, -> { where(used_at: nil).where("expires_at > ?", Time.current) }
    scope :expired, -> { where("expires_at <= ?", Time.current) }
    scope :used, -> { where.not(used_at: nil) }

    before_validation :set_defaults, on: :create

    def expired?
      expires_at <= Time.current
    end

    def used?
      used_at.present?
    end

    def valid_for_use?
      !expired? && !used?
    end

    def use!(ip: nil, user_agent: nil)
      with_lock do
        return false unless valid_for_use?

        update!(
          used_at: Time.current,
          ip_address: ip,
          user_agent: user_agent
        )
      end
    end

    def self.consume_by_token(token, ip:, user_agent:)
      link = find_by(token: token)

      return unless link

      link.use!(ip: ip, user_agent: user_agent) ? link : nil
    end

    def self.consume_by_email_and_code(email, code, ip:, user_agent:)
      cleaned_code  = code&.upcase&.strip
      cleaned_email = email&.downcase&.strip

      # Use configured email attribute
      email_attr = PasskeyAuth.user_email_attribute
      link = includes(:user).find_by(short_code: cleaned_code, user: { email_attr => cleaned_email })

      return unless link

      link.use!(ip: ip, user_agent: user_agent) ? link : nil
    end

    def self.generate_short_code
      ShortCode.generate
    end

    def self.cleanup_expired
      expired.destroy_all
    end

    def invalid_reason
      if expired?
        :expired
      elsif used?
        :used
      else
        :generic
      end
    end

    private

    def set_defaults
      self.short_code ||= self.class.generate_short_code
      self.expires_at ||= PasskeyAuth.magic_link_expiration.from_now
    end
  end
end
