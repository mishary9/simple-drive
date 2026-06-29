require "net/ftp"
require "stringio"

module Storage
  class FtpStorage < BaseStorage
    def initialize
      @host     = AppConfig.ftp_host
      @port     = AppConfig.ftp_port
      @user     = AppConfig.ftp_user
      @password = AppConfig.ftp_password
      @dir      = AppConfig.ftp_dir
    end

    def write(key, data)
      ftp_connect do |ftp|
        ftp.storbinary("STOR #{key}", StringIO.new(data.b), Net::FTP::DEFAULT_BLOCKSIZE)
      end
    end

    def read(key)
      buffer = String.new("", encoding: "BINARY")
      ftp_connect do |ftp|
        ftp.retrbinary("RETR #{key}", Net::FTP::DEFAULT_BLOCKSIZE) { |chunk| buffer << chunk }
      end
      buffer
    rescue Net::FTPPermError => e
      raise Storage::NotFoundError.new(key) if e.message.start_with?("550")
      raise
    end

    def exists?(key)
      ftp_connect { |ftp| ftp.size(key) }
      true
    rescue Net::FTPPermError
      false
    end

    private

    def ftp_connect
      ftp = Net::FTP.new
      ftp.connect(@host, @port)
      ftp.login(@user, @password)
      ftp.passive = true
      ftp.binary  = true
      ftp.chdir(@dir) if @dir && @dir != "/"
      yield ftp
    ensure
      ftp&.close
    end
  end
end
