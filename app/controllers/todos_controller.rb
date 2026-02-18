class TodosController < ApplicationController
  before_action :authorize_request
  before_action :set_todo, only: [:show, :update, :destroy]

  def index
    @todos = @current_user.todos.includes(:items)
    render json: @todos.to_json(include: :items), status: :ok
  end

  def show
    render json: @todo.to_json(include: :items), status: :ok
  end

  def create
    @todo = @current_user.todos.create!(todo_params)
    render json: @todo, status: :created
  end

  def update
    @todo.update!(todo_params)
    render json: @todo, status: :ok
  end

  def destroy
    @todo.destroy
    head :no_content
  end

  private

  def set_todo
    @todo = @current_user.todos.find(params[:id])
  end

  def todo_params
    params.permit(:title, :created_by)
  end
end