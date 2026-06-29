module Api
  module V1
    class BlobsController < ApplicationController
      def create
        create_params = blob_create_params
        missing_fields = required_blob_fields.select { |field| create_params[field].blank? }
        return render_error("Missing required field(s): #{missing_fields.join(', ')}", :bad_request) if missing_fields.any?

        binary_data = Blobs::DecodePayload.call!(create_params[:data])

        blob = Blob.new(
          id:              create_params[:id],
          storage_backend: AppConfig.storage_backend,
          byte_size:       binary_data.bytesize
        )

        ApplicationRecord.transaction do
          blob.save!
          STORAGE_BACKEND.write(blob.key, binary_data)
        end

        render json: {
          id:         blob.id,
          data:       create_params[:data],
          size:       blob.byte_size.to_s,
          created_at: blob.created_at.utc.iso8601
        }, status: :created

      rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
        render json: { error: "id already exists", id: params[:id] }, status: :conflict
      rescue Blobs::DecodePayload::InvalidBase64Data
        render json: { error: "data is not valid base64" }, status: :unprocessable_entity
      end

      def show
        blob = Blob.find(params[:id])
        binary_data = STORAGE_BACKEND.read(blob.key)

        render json: {
          id:         blob.id,
          data:       Base64.strict_encode64(binary_data),
          size:       blob.byte_size.to_s,
          created_at: blob.created_at.utc.iso8601
        }

      rescue ActiveRecord::RecordNotFound
        render_error("Blob not found", :not_found)
      rescue Storage::NotFoundError
        render_error("Blob data not found in storage", :not_found)
      end

      private

      def required_blob_fields
        %i[id data]
      end

      def blob_create_params
        params.permit(:id, :data)
      end

      def render_error(message, status)
        render json: { error: message }, status: status
      end
    end
  end
end
