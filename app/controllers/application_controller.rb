class ApplicationController < ActionController::API
  before_action :set_default_response_format

  private

  def set_default_response_format
    request.format = :json
  end

  def render_error(message, status: :unprocessable_entity)
    render json: { error: message }, status: status
  end

  def render_errors(errors, status: :unprocessable_entity)
    render json: { errors: errors }, status: status
  end
end
