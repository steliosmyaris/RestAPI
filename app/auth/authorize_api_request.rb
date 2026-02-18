class AuthorizeApiRequest
  def initialize(headers = {})
    @headers = headers
  end

  def call
    { user: user }
  end

  private

  def user
    @user ||= User.find(decoded_auth_token[:user_id])
  rescue ActiveRecord::RecordNotFound => e
    raise ExceptionHandler::InvalidToken, e.message
  end

  def decoded_auth_token
    @decoded_auth_token ||= JsonWebToken.decode(http_auth_header)
  end

  def http_auth_header
    if @headers["Authorization"].present?
      return @headers["Authorization"].split(" ").last
    end
    raise ExceptionHandler::MissingToken, "Missing token"
  end
end