module Storage
  class NotFoundError < StandardError
    def initialize(key)
      super("Blob not found in storage: #{key}")
    end
  end
end
