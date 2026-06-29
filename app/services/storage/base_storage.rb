module Storage
  class BaseStorage
    def write(id, data)
      raise NotImplementedError, "#{self.class}#write not implemented"
    end

    def read(id)
      raise NotImplementedError, "#{self.class}#read not implemented"
    end

    def exists?(id)
      raise NotImplementedError, "#{self.class}#exists? not implemented"
    end
  end
end