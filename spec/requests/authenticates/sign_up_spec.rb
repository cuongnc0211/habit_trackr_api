require 'rails_helper'

RSpec.describe 'User signup', type: :request do 
  describe "POST /signup" do
    let(:valid_params) do
      {
        email: 'email@example.com',
        password: 'thisispw',
        password_confirmation: 'thisispw'
      }
    end

    # signup happy path, not contain pasword
    it 'sign_up success' do
      post "/api/v1/sign_up", params: valid_params

      expect(response).to have_http_status(:created)
      data = JSON.parse(response.body)

      expect(data).to include("token")
    end

    # lack of fields
    context "lack of fields" do
      let(:params) do
        {
          email: 'nopw@example.com'
        }
      end

      it 'return error' do
        post "/api/v1/sign_up", params: params

        expect(response).to have_http_status(:unprocessable_entity)
        data = JSON.parse(response.body)

        expect(data).to include("error")
        expect(data['error']).to include("Password can't be blank")
      end
    end

    # existed email
    context "existed" do
      let(:existed_params) do
        {
          email: 'existed@example.com',
          password: 'thisispw',
          password_confirmation: 'thisispw'
        }
      end

      before do
        User.create(email: 'existed@example.com', password: 'password')
      end

      it 'return error' do
        post "/api/v1/sign_up", params: existed_params

        expect(response).to have_http_status(:unprocessable_entity)
        data = JSON.parse(response.body)
        expect(data).to include("error")
        expect(data['error']).to include("Email has already been taken")
      end
    end

    # invalid email format
    context "invalid email format" do
      let(:params) do
        {
          email: 'notanemail.com',
          password: 'thisispw',
          password_confirmation: 'thisispw'
        }
      end

      it 'return error' do
        post "/api/v1/sign_up", params: params

        expect(response).to have_http_status(:unprocessable_entity)
        data = JSON.parse(response.body)

        expect(data).to include("error")
        expect(data['error']).to include("Email is not a valid email")
      end
    end

    # password confirmation is not match
    context "password confirmation not match" do
      let(:params) do
        {
          email: 'notanemail.com',
          password: 'thisispw',
          password_confirmation: 'thisispw2'
        }
      end

      it 'return error' do
        post "/api/v1/sign_up", params: params

        expect(response).to have_http_status(:unprocessable_entity)
        data = JSON.parse(response.body)

        expect(data).to include("error")
        expect(data['error']).to include("Password confirmation doesn't match Password")
      end
    end
  end
end
