module AppConfig
  module_function
  # JWT
  def jwt_secret
    Rails.application.credentials.dig(:jwt, :secret_key) || ENV.fetch("JWT_SECRET_KEY")
  end

  def jwt_expiry_hours
    ENV.fetch("TOKEN_EXPIRY_HOURS", "24").to_i
  end

  def jwt_algorithm
    ENV.fetch("JWT_ALGORITHM", "HS256")
  end

  def storage_backend
    ENV.fetch("STORAGE_BACKEND", "local")
  end

  def local_storage_path
    ENV.fetch("LOCAL_STORAGE_PATH", Rails.root.join("storage/blobs").to_s)
  end

  def aws_access_key
    Rails.application.credentials.dig(:aws, :access_key) || ENV.fetch("AWS_ACCESS_KEY")
  end

  def aws_secret_key
    Rails.application.credentials.dig(:aws, :secret_access_key) || ENV.fetch("AWS_SECRET_ACCESS_KEY")
  end

  def aws_region
    Rails.application.credentials.dig(:aws, :region) || ENV.fetch("AWS_REGION")
  end

  def aws_bucket
    Rails.application.credentials.dig(:aws, :bucket_name) || ENV.fetch("AWS_BUCKET_NAME")
  end

  def ftp_host
    ENV.fetch("FTP_HOST", "localhost")
  end

  def ftp_port
    ENV.fetch("FTP_PORT", "21").to_i
  end

  def ftp_user
    ENV.fetch("FTP_USER", "ftpuser")
  end

  def ftp_password
    ENV.fetch("FTP_PASSWORD", "ftppassword")
  end

  def ftp_dir
    ENV.fetch("FTP_DIR", "/")
  end

  def validates!
    jwt_secret
    storage_backend
    local_storage_path
    if storage_backend == "aws"
      aws_access_key
      aws_secret_key
      aws_region
      aws_bucket
    end
    if storage_backend == "ftp"
      ftp_host
      ftp_user
      ftp_password
    end
  end
end

AppConfig.validates!
