require 'rails_helper'

RSpec.describe 'Todos API', type: :request do
  let(:user) { User.create!(name: 'Test', email: 'test@test.com', password: 'password123') }
  let(:token) { JsonWebToken.encode(user_id: user.id) }
  let(:headers) { { 'Authorization' => "Bearer #{token}" } }

  describe 'GET /todos' do
    before { user.todos.create!(title: 'Test Todo', created_by: 'Test') }

    it 'returns all todos' do
      get '/todos', headers: headers
      expect(response).to have_http_status(200)
    end
  end

  describe 'POST /todos' do
    it 'creates a todo' do
      post '/todos', params: { title: 'New Todo', created_by: 'Test' }, headers: headers
      expect(response).to have_http_status(201)
    end
  end

  describe 'PUT /todos/:id' do
    let(:todo) { user.todos.create!(title: 'Old', created_by: 'Test') }

    it 'updates a todo' do
      put "/todos/#{todo.id}", params: { title: 'Updated' }, headers: headers
      expect(response).to have_http_status(200)
    end
  end

  describe 'DELETE /todos/:id' do
    let(:todo) { user.todos.create!(title: 'Delete me', created_by: 'Test') }

    it 'deletes a todo' do
      delete "/todos/#{todo.id}", headers: headers
      expect(response).to have_http_status(204)
    end
  end
end