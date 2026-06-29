module Storage
  class DatabaseStorage < BaseStorage
    def write(key, data)
      BlobDataEntry.create!(key: key, data: data)
    end

    def read(key)
      BlobDataEntry.find(key).data
    rescue ActiveRecord::RecordNotFound
      raise Storage::NotFoundError.new(key)
    end

    def exists?(key)
      BlobDataEntry.exists?(key: key)
    end
  end
end
