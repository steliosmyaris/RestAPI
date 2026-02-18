class ItemsController < ApplicationController
  before_action :authorize_request
  before_action :set_todo
  before_action :set_item, only: [:show, :update, :destroy]

  def show
    render json: @item, status: :ok
  end

  def create
    @item = @todo.items.create!(item_params)
    render json: @item, status: :created
  end

  def update
    @item.update!(item_params)
    render json: @item, status: :ok
  end

  def destroy
    @item.destroy
    head :no_content
  end

  private

  def set_todo
    @todo = @current_user.todos.find(params[:todo_id])
  end

  def set_item
    @item = @todo.items.find(params[:id])
  end

  def item_params
    params.permit(:name, :done)
  end
end