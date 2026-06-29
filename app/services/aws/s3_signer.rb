require "openssl"
require "time"
require "digest"
require "uri"

module Aws
  class S3Signer
    ALGORITHM = "AWS4-HMAC-SHA256"
    SERVICE   = "s3"

    def initialize(access_key, secret_key, region)
      @access_key = access_key
      @secret_key = secret_key
      @region     = region
    end

    def sign(method, host, path, payload, query = "", datetime = Time.now.utc)
      amz_date     = datetime.strftime("%Y%m%dT%H%M%SZ")
      date_stamp   = datetime.strftime("%Y%m%d")
      payload_hash = Digest::SHA256.hexdigest(payload.to_s)

      canonical_uri     = encode_path(path)
      canonical_headers = "host:#{host}\nx-amz-content-sha256:#{payload_hash}\nx-amz-date:#{amz_date}\n"
      signed_headers    = "host;x-amz-content-sha256;x-amz-date"

      canonical_request = [
        method,
        canonical_uri,
        query,
        canonical_headers,
        signed_headers,
        payload_hash
      ].join("\n")

      credential_scope = "#{date_stamp}/#{@region}/#{SERVICE}/aws4_request"

      string_to_sign = [
        ALGORITHM,
        amz_date,
        credential_scope,
        Digest::SHA256.hexdigest(canonical_request)
      ].join("\n")

      signing_key = derive_signing_key(date_stamp)
      signature   = OpenSSL::HMAC.hexdigest("SHA256", signing_key, string_to_sign)

      {
        "x-amz-date"             => amz_date,
        "x-amz-content-sha256"   => payload_hash,
        "Authorization"          => "#{ALGORITHM} Credential=#{@access_key}/#{credential_scope}, SignedHeaders=#{signed_headers}, Signature=#{signature}"
      }
    end

    private

    # URI-encode each path segment individually (S3 uses single encoding, not double).
    def encode_path(path)
      path.split("/").map { |seg| URI.encode_uri_component(seg) }.join("/")
    end

    def derive_signing_key(date_stamp)
      k_date    = OpenSSL::HMAC.digest("SHA256", "AWS4#{@secret_key}", date_stamp)
      k_region  = OpenSSL::HMAC.digest("SHA256", k_date, @region)
      k_service = OpenSSL::HMAC.digest("SHA256", k_region, SERVICE)
      OpenSSL::HMAC.digest("SHA256", k_service, "aws4_request")
    end
  end
end
