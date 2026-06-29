require "fileutils"

module Storage
  class LocalStorage < BaseStorage
    def initialize(base_path)
      @base_path = Pathname.new(base_path)
      FileUtils.mkdir_p(@base_path)
    end

    def write(key, data)
      tmp_path = @base_path.join(".tmp_#{SecureRandom.hex(8)}")
      tmp_path.binwrite(data)
      File.rename(tmp_path, path_for(key))
    rescue
      tmp_path.delete if tmp_path&.exist?
      raise
    end

    def read(key)
      path_for(key).binread
    rescue Errno::ENOENT
      raise Storage::NotFoundError.new(key)
    end

    def exists?(key)
      path_for(key).exist?
    end

    private

    def path_for(key)
      @base_path.join(key)
    end
  end
end
