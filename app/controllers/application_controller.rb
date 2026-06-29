class ApplicationController < ActionController::API
  before_action :authenticate_user!

  rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing
  rescue_from JWT::ExpiredSignature,              with: :handle_expired_token
  rescue_from JWT::DecodeError,                   with: :handle_unauthorized

  # global for logging requests (interceptor)
  around_action :log_request

  private

  def authenticate_user!
    auth_header = request.headers["Authorization"]
    token = auth_header&.split(" ")&.last
    unless token
      render json: { error: "Please login to access this resource" }, status: :unauthorized
      return
    end

    decoded = JsonWebToken.decode(token)
    @current_user = User.find(decoded["user_id"])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Unauthorized" }, status: :unauthorized
  end

  def current_user
    @current_user
  end

  def render_error(message, status)
    render json: { error: message }, status: status
  end

  def handle_parameter_missing(e)
    render_error("Missing required parameter: #{e.param}", :bad_request)
  end

  def handle_expired_token(_e)
    render_error("Token expired", :unauthorized)
  end

  def handle_unauthorized(_e)
    render_error("Unauthorized", :unauthorized)
  end

  def log_request
    Rails.logger.info({
      event:  "request.start",
      method: request.method,
      path:   request.path,
      ip:     request.remote_ip,
      user_id: current_user&.id
    }.to_json)

    yield

    Rails.logger.info({
      event:  "request.end",
      status: response.status
    }.to_json)
  rescue => e
    Rails.logger.error({
      event:   "request.error",
      error:   e.class.name,
      message: e.message
    }.to_json)
    raise
  end
end
