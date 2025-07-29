module Api
  class V1::AuthenticateController < BaseController
    def sign_up
      user = User.new(user_params)
      user.save!

      token = encode_token(user_id: user.id)
      render json: { token: token }, status: :created
    end

    private

    def user_params
      params.permit(:email, :password, :password_confirmation)
    end

    def encode_token(payload)
      JWT.encode(payload, Rails.application.credentials.secret_key_base)
    end
  end
end
