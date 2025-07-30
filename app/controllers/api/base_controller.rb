class Api::BaseController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from ::UnauthorizedError do |e|
    response.set_header('WWW-Authenticate', 'Bearer error="invalid_token"')
    render json: { error: 'unauthorized', message: e.message }, status: :unauthorized
  end
  rescue_from JWT::DecodeError, JWT::ExpiredSignature do
    response.set_header('WWW-Authenticate', 'Bearer error="invalid_token"')
    render json: { error: 'unauthorized' }, status: :unauthorized
  end

  private

  def record_not_found
    render json: { error: error.message }, status: :not_found
  end

  def unprocessable_entity(error)
    render json: { error: error.record.errors.full_messages }, status: :unprocessable_entity
  end
end