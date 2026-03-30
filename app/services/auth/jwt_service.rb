module Auth
  class JwtService
    ALGORITHM = "HS256"
    EXPIRY    = 24.hours

    def self.encode(payload)
      payload[:exp] = EXPIRY.from_now.to_i
      JWT.encode(payload, secret, ALGORITHM)
    end

    def self.decode(token)
      body = JWT.decode(token, secret, true, { algorithm: ALGORITHM })[0]
      HashWithIndifferentAccess.new(body)
    rescue JWT::DecodeError
      nil
    end

    def self.secret
      Rails.application.secret_key_base
    end
  end
end
