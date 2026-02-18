require 'swagger_helper'

RSpec.describe 'Todo API', type: :request do

  path '/signup' do
    post 'Sign up' do
      tags 'Authentication'
      consumes 'application/json'
      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          email: { type: :string },
          password: { type: :string },
          password_confirmation: { type: :string }
        },
        required: ['name', 'email', 'password', 'password_confirmation']
      }
      response '201', 'user created' do
        let(:user) { { name: 'Test', email: 'test@test.com', password: 'password123', password_confirmation: 'password123' } }
        run_test!
      end
    end
  end

  path '/auth/login' do
    post 'Login' do
      tags 'Authentication'
      consumes 'application/json'
      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string },
          password: { type: :string }
        },
        required: ['email', 'password']
      }
      response '200', 'login successful' do
        let(:credentials) { { email: 'test@test.com', password: 'password123' } }
        before { User.create!(name: 'Test', email: 'test@test.com', password: 'password123') }
        run_test!
      end
    end
  end

  path '/todos' do
    get 'List all todos' do
      tags 'Todos'
      security [bearer_auth: []]
      response '200', 'todos listed' do
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: User.create!(name: 'T', email: 'a@a.com', password: 'pass123').id)}" }
        run_test!
      end
    end

    post 'Create a todo' do
      tags 'Todos'
      security [bearer_auth: []]
      consumes 'application/json'
      parameter name: :todo, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          created_by: { type: :string }
        },
        required: ['title', 'created_by']
      }
      response '201', 'todo created' do
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: User.create!(name: 'T', email: 'b@b.com', password: 'pass123').id)}" }
        let(:todo) { { title: 'Test Todo', created_by: 'Test' } }
        run_test!
      end
    end
  end

  path '/todos/{id}' do
    parameter name: :id, in: :path, type: :integer

    get 'Get a todo' do
      tags 'Todos'
      security [bearer_auth: []]
      response '200', 'todo found' do
        let(:user) { User.create!(name: 'T', email: 'c@c.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:id) { user.todos.create!(title: 'Test', created_by: 'Test').id }
        run_test!
      end
    end

    put 'Update a todo' do
      tags 'Todos'
      security [bearer_auth: []]
      consumes 'application/json'
      parameter name: :todo, in: :body, schema: {
        type: :object,
        properties: { title: { type: :string } }
      }
      response '200', 'todo updated' do
        let(:user) { User.create!(name: 'T', email: 'd@d.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:id) { user.todos.create!(title: 'Test', created_by: 'Test').id }
        let(:todo) { { title: 'Updated' } }
        run_test!
      end
    end

    delete 'Delete a todo' do
      tags 'Todos'
      security [bearer_auth: []]
      response '204', 'todo deleted' do
        let(:user) { User.create!(name: 'T', email: 'e@e.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:id) { user.todos.create!(title: 'Test', created_by: 'Test').id }
        run_test!
      end
    end
  end

  path '/todos/{todo_id}/items' do
    parameter name: :todo_id, in: :path, type: :integer

    post 'Create a todo item' do
      tags 'Items'
      security [bearer_auth: []]
      consumes 'application/json'
      parameter name: :item, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          done: { type: :boolean }
        },
        required: ['name']
      }
      response '201', 'item created' do
        let(:user) { User.create!(name: 'T', email: 'f@f.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:todo_id) { user.todos.create!(title: 'Test', created_by: 'Test').id }
        let(:item) { { name: 'Test Item', done: false } }
        run_test!
      end
    end
  end

  path '/todos/{todo_id}/items/{id}' do
    parameter name: :todo_id, in: :path, type: :integer
    parameter name: :id, in: :path, type: :integer

    get 'Get a todo item' do
      tags 'Items'
      security [bearer_auth: []]
      response '200', 'item found' do
        let(:user) { User.create!(name: 'T', email: 'g@g.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:todo) { user.todos.create!(title: 'Test', created_by: 'Test') }
        let(:todo_id) { todo.id }
        let(:id) { todo.items.create!(name: 'Item', done: false).id }
        run_test!
      end
    end

    put 'Update a todo item' do
      tags 'Items'
      security [bearer_auth: []]
      consumes 'application/json'
      parameter name: :item, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          done: { type: :boolean }
        }
      }
      response '200', 'item updated' do
        let(:user) { User.create!(name: 'T', email: 'h@h.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:todo) { user.todos.create!(title: 'Test', created_by: 'Test') }
        let(:todo_id) { todo.id }
        let(:id) { todo.items.create!(name: 'Item', done: false).id }
        let(:item) { { done: true } }
        run_test!
      end
    end

    delete 'Delete a todo item' do
      tags 'Items'
      security [bearer_auth: []]
      response '204', 'item deleted' do
        let(:user) { User.create!(name: 'T', email: 'i@i.com', password: 'pass123') }
        let(:Authorization) { "Bearer #{JsonWebToken.encode(user_id: user.id)}" }
        let(:todo) { user.todos.create!(title: 'Test', created_by: 'Test') }
        let(:todo_id) { todo.id }
        let(:id) { todo.items.create!(name: 'Item', done: false).id }
        run_test!
      end
    end
  end
end