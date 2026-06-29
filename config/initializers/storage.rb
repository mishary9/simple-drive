Rails.application.config.after_initialize do
  ::STORAGE_BACKEND = case AppConfig.storage_backend
  when "local"
    Storage::LocalStorage.new(Rails.root.join(AppConfig.local_storage_path))
  when "database"
    Storage::DatabaseStorage.new
  when "aws"
    Storage::AwsStorage.new
  when "ftp"
    Storage::FtpStorage.new
  else
    raise "Unknown STORAGE_BACKEND: #{AppConfig.storage_backend}"
  end
end
