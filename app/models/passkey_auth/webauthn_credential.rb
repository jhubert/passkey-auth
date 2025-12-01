# frozen_string_literal: true

module PasskeyAuth
  class WebauthnCredential < ApplicationRecord
    self.table_name = "passkey_auth_webauthn_credentials"

    belongs_to :user, class_name: PasskeyAuth.user_model_name, foreign_key: :user_id

    validates :external_id, presence: true, uniqueness: true
    validates :public_key, presence: true
    validates :nickname, presence: true, uniqueness: { scope: :user_id }
    validates :sign_count, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  end
end
