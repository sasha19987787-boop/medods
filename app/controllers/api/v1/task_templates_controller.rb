class Api::V1::TaskTemplatesController < ApplicationController
  before_action :set_template, only: [ :show, :update, :destroy ]

  # GET /api/v1/task_templates/instances
  def instances
    if params[:start_date].blank? || params[:end_date].blank?
      return render json: { error: "Параметры start_date и end_date обязательны" }, status: :bad_request
    end

    all_tasks = TaskGeneratorService.new(
      start_date: params[:start_date],
      end_date: params[:end_date]
    ).call

    if params[:status].present?
      target = TaskInstance.statuses.key?(params[:status]) ? params[:status] : TaskInstance.statuses.invert[params[:status].to_i]
      all_tasks.select! { |task| task[:status] == target }
    end

    render json: all_tasks, status: :ok
  end

  def index
    @templates = TaskTemplate.includes(:tags).all
    render json: @templates.as_json(include: :tags), status: :ok
  end

  # GET /api/v1/task_templates/:id
  def show
    render json: @template.as_json(include: :tags), status: :ok
  end

  # POST /api/v1/task_templates
  def create
    TaskTemplate.transaction do
      @template = TaskTemplate.new(template_params.except(:tags))
      assign_tags_by_names(template_params[:tags])

      if @template.save
        render json: @template.as_json(include: :tags), status: :created
      else
        render json: { errors: @template.errors.full_messages }, status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # PATCH/PUT /api/v1/task_templates/:id
  def update
    TaskTemplate.transaction do
      assign_tags_by_names(template_params[:tags]) if template_params.key?(:tags)

      if @template.update(template_params.except(:tags))
        render json: @template.as_json(include: :tags), status: :ok
      else
        render json: { errors: @template.errors.full_messages }, status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordInvalid => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  # DELETE /api/v1/task_templates/:id
  def destroy
    @template.destroy
    head :no_content
  end

  private

  def set_template
    @template = TaskTemplate.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Шаблон задачи не найден" }, status: :not_found
  end

  def assign_tags_by_names(tag_names)
    return unless tag_names.is_a?(Array)

    @template.tags = tag_names.map do |name|
      next if name.blank?
      Tag.find_or_create_by!(name: name.strip.downcase)
    end.compact
  end

  def template_params
    params.require(:task_template).permit(
      :title,
      :description,
      :recurrence_type,
      :start_date,
      :end_date,
      recurrence_params: {},
      tags: []
    )
  end
end
