class AuthenticationController < ApplicationController
  def login
    token = AuthenticateUser.new(auth_params[:email], auth_params[:password]).call
    render json: { token: token }, status: :ok
  end

  def logout
    render json: { message: "Logged out successfully" }, status: :ok
  end

  private

  def auth_params
    params.permit(:email, :password)
  end
end