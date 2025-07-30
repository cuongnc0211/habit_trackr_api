require 'rails_helper'

RSpec.describe 'login API', type: :request do
  describe '/login' do
    let!(:user) { create(:user, email: 'user_1@example.com', password: 'password') }
    let(:valid_params) do
      {
        email: 'user_1@example.com',
        password: 'password'
      }
    end

    # login success
    it 'login success' do
      post('/api/v1/login', params: valid_params)

      expect(response).to have_http_status(:success)
      data = JSON.parse(response.body)
      expect(data).to include('token')
    end

    # email not exist
    context 'login faield' do
      let(:params) do
        {
          email: 'not_existed@example.com',
          password: 'password'
        }
      end

      it 'login failed' do
        post('/api/v1/login', params: params)
        expect(response).to have_http_status(:unauthorized)

        data = JSON.parse(response.body)
        expect(data).to include('error')
      end
    end

    # wrong password
    context 'wrong password' do
      let(:params) do
        {
          email: 'user_1@example.com',
          password: 'wrong_password'
        }
      end

      it 'login failed' do
        post('/api/v1/login', params: params)
        expect(response).to have_http_status(:unauthorized)

        data = JSON.parse(response.body)
        expect(data).to include('error')
      end
    end
  end
end
