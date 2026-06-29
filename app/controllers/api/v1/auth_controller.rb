module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: [ :login ]

      def login
        user = User.find_by(username: login_params[:username])

        if user&.authenticate(login_params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render json: { token: token }, status: :ok
        else
          render json: { error: "Invalid username or password" }, status: :unauthorized
        end
      end

      private

      def login_params
        params.require(:user).permit(:username, :password)
      end
    end
  end
end
