# frozen_string_literal: true

module PasskeyAuth
  class MagicLink
    class ShortCode
      # Based on the Crockford alphabet: https://www.crockford.com/base32.html
      ALPHABET = "0123456789ABCDEFGHJKMNPQRSTVWXYZ".freeze
      CHARS    = ALPHABET.chars.freeze
      BASE     = CHARS.size
      DEFAULT_LENGTH = 8

      def self.generate(length = DEFAULT_LENGTH)
        Array.new(length) { CHARS[SecureRandom.random_number(BASE)] }.join
      end

      # Format code for display (e.g., "1234-5678")
      def self.format(code)
        return nil if code.blank?

        sprintf("%s%s%s%s-%s%s%s%s", *code.chars)
      end

      # Clean user input by removing any formatting and uppercase
      def self.clean(code)
        code.to_s.upcase.gsub(/[^A-Z0-9]/, "")
      end
    end
  end
end
