module Storage
  class AwsStorage < BaseStorage
    def initialize
      @client = Aws::S3Client.new
    end

    def write(key, data)
      @client.upload_file(key, data)
    end

    def read(key)
      data = @client.fetch_file(key)
      raise Storage::NotFoundError.new(key) if data.nil?
      data
    end

    def exists?(key)
      @client.file_exists?(key)
    end
  end
end
