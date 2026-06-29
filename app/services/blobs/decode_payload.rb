module Blobs
  module DecodePayload
    class InvalidBase64Data < StandardError; end

    def self.call!(encoded_data)
      raise InvalidBase64Data unless encoded_data.is_a?(String) && encoded_data.present?

      binary_data = Base64.strict_decode64(encoded_data)
      reencoded_data = Base64.strict_encode64(binary_data)

      # Ensure the provided input is strict and round-trips losslessly.
      raise InvalidBase64Data, "data failed base64 round-trip validation" unless reencoded_data == encoded_data

      binary_data
    rescue ArgumentError
      raise InvalidBase64Data, "data is not valid base64"
    end
  end
end