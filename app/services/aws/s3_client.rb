require "net/http"
require "uri"

module Aws
  class S3Client
    def initialize
      @bucket = AppConfig.aws_bucket
      @region = AppConfig.aws_region
      @host   = "#{@bucket}.s3.#{@region}.amazonaws.com"
      @signer = Aws::S3Signer.new(
        AppConfig.aws_access_key,
        AppConfig.aws_secret_key,
        @region
      )
    end

    def upload_file(key, data)
      path    = normalize_path(key)
      uri     = URI("https://#{@host}#{path}")
      headers = @signer.sign("PUT", @host, path, data)

      req = Net::HTTP::Put.new(uri)
      req.body                    = data
      req["host"]                 = @host
      req["x-amz-date"]           = headers["x-amz-date"]
      req["x-amz-content-sha256"] = headers["x-amz-content-sha256"]
      req["Authorization"]        = headers["Authorization"]
      req["Content-Length"]       = data.bytesize.to_s

      res = http_request(uri, req)

      raise "S3 upload failed (#{res.code}): #{res.body}" unless res.is_a?(Net::HTTPSuccess)

      true
    end

    def fetch_file(key)
      path    = normalize_path(key)
      uri     = URI("https://#{@host}#{path}")
      headers = @signer.sign("GET", @host, path, "")

      req = Net::HTTP::Get.new(uri)
      req["host"]                 = @host
      req["x-amz-date"]           = headers["x-amz-date"]
      req["x-amz-content-sha256"] = headers["x-amz-content-sha256"]
      req["Authorization"]        = headers["Authorization"]

      res = http_request(uri, req)

      case res
      when Net::HTTPSuccess
        res.body
      when Net::HTTPNotFound
        nil
      else
        raise "S3 fetch failed (#{res.code}): #{res.body}"
      end
    end

    def file_exists?(key)
      path    = normalize_path(key)
      uri     = URI("https://#{@host}#{path}")
      headers = @signer.sign("HEAD", @host, path, "")

      req = Net::HTTP::Head.new(uri)
      req["host"]                 = @host
      req["x-amz-date"]           = headers["x-amz-date"]
      req["x-amz-content-sha256"] = headers["x-amz-content-sha256"]
      req["Authorization"]        = headers["Authorization"]

      res = http_request(uri, req)

      res.is_a?(Net::HTTPSuccess)
    end

    private

    def normalize_path(key)
      key.start_with?("/") ? key : "/#{key}"
    end

    def http_request(uri, req)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(req) }
    end
  end
end
