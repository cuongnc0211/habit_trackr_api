module Api
  class V1::AuthenticateController < BaseController
    ALGORITHM = 'HS256'
    TOKEN_VALID_TIME = 15.day

    def sign_up
      user = User.new(user_params)
      user.save!

      token = encode_token jwt_payload(user)
      render json: { token: token }, status: :created
    end

    def login
      user = User.find_by(email: params[:email])

      if user&.authenticate(params[:password])
        token = encode_token jwt_payload(user)
        render json: { token: token }, status: :ok
      else
        raise UnauthorizedError, "Invalid email or password"
      end
    end

    private

    def user_params
      params.permit(:email, :password, :password_confirmation)
    end

    def encode_token(payload)
      JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
    end

    def decode_token(token)
      JWT.decode(
        token,
        Rails.application.credentials.secret_key_base,
        true,
        { algorithm: 'HS256' }
      )
    end

    def jwt_payload(user)
      {
        user_id: user.id,
        expires_at: Time.zone.now + TOKEN_VALID_TIME
      }
    end
  end
end
