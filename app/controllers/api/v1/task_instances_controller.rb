class Api::V1::TaskInstancesController < ApplicationController
  before_action :set_template

  # POST /api/v1/task_templates/:task_template_id/task_instances/:date
  def create
    # 1. Находим существующий экземпляр дня или инициализируем новый (если это первый клик)
    # params[:date] приходит в формате "YYYY-MM-DD" прямо из URL роута
    @instance = @template.task_instances.find_or_initialize_by(date: params[:date])

    # 2. Обновляем параметры (status и опциональный custom_time для переноса)
    if @instance.update(instance_params)
      render json: @instance.as_json(only: [ :id, :task_template_id, :date, :status, :custom_time ]), status: :ok
    else
      render json: { errors: @instance.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/task_templates/:task_template_id/task_instances/:date
  # Перенаправляем на метод create, чтобы фронтенду было всё равно, какой HTTP-метод использовать
  def update
    create
  end

  private

  # Находим шаблон задачи по вложенному ID
  def set_template
    @template = TaskTemplate.find(params[:task_template_id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Шаблон задачи не найден" }, status: :not_found
  end

  # Безопасная фильтрация входящих параметров
  def instance_params
    params.require(:task_instance).permit(:status, :custom_time)
  end
end
