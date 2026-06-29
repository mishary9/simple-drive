class JsonWebToken


   def self.encode(payload)
    expiry = AppConfig.jwt_expiry_hours.hours.from_now.to_i
    JWT.encode(payload.merge(:exp => expiry), AppConfig.jwt_secret, AppConfig.jwt_algorithm)
   end

   def self.decode(token)
    body = JWT.decode(token, AppConfig.jwt_secret, true, {algorithm: AppConfig.jwt_algorithm})
    HashWithIndifferentAccess.new(body[0])
   end

end