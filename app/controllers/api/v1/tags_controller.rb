class Api::V1::TagsController < ApplicationController
  # GET /api/v1/tags
  def index
    @tags = Tag.all
    render json: @tags, status: :ok
  end

  # POST /api/v1/tags
  # Тело запроса: { "name": "срочно" }
  def create
    if params[:name].blank?
      return render json: { error: "Имя тега обязательно" }, status: :bad_request
    end

    @tag = Tag.new(name: params[:name].strip.downcase)

    if @tag.save
      render json: @tag, status: :created
    else
      render json: { errors: @tag.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # DELETE /api/v1/tags/:name
  # Пример: DELETE /api/v1/tags/срочно
  def destroy
    @tag = Tag.find_by!(name: params[:name].strip.downcase)

    if @tag.destroy
      head :no_content
    else
      render json: { errors: @tag.errors.full_messages }, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Тег не найден" }, status: :not_found
  end
end
