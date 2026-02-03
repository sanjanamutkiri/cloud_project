class ApplicationController < ActionController::API
  include ExceptionHandler

  # Authenticate request using JWT token
  # Call this as a before_action in controllers that require authentication
  def authenticate_request
    @current_user = Authentication::AuthenticateRequest.new(request.headers).call
    render_unauthorized unless @current_user
  end

  # Get current authenticated user
  # @return [User, nil] Current user or nil
  def current_user
    @current_user
  end

  private

  # Render unauthorized error response
  def render_unauthorized(message = 'Unauthorized access')
    render json: {
      error: 'Unauthorized',
      message: message,
      code: 'UNAUTHORIZED',
      timestamp: Time.current.iso8601
    }, status: :unauthorized
  end
end
