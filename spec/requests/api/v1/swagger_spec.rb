require 'swagger_helper'

RSpec.describe 'MIS Task Tracker API', type: :request do
  path '/api/v1/task_templates/instances' do
    get 'Получение сгенерированной сетки задач' do
      tags 'Календарь Задач'
      produces 'application/json'
      parameter name: :start_date, in: :query, type: :string, description: 'Дата начала периода (YYYY-MM-DD)', required: true
      parameter name: :end_date, in: :query, type: :string, description: 'Дата окончания периода (YYYY-MM-DD)', required: true
      parameter name: :status, in: :query, type: :string, description: 'Фильтр по статусу (число или строка)', required: false

      response '200', 'Сетка задач успешно сгенерирована' do
        schema type: :array, items: {
          type: :object,
          properties: {
            id: { type: :integer, nullable: true },
            task_template_id: { type: :integer },
            title: { type: :string },
            description: { type: :string, nullable: true },
            date: { type: :string },
            status: { type: :string },
            custom_time: { type: :string, nullable: true },
            tags: { type: :array, items: { type: :string } }
          }
        }
        run_test!
      end

      response '400', 'Отсутствуют обязательные параметры дат' do
        run_test!
      end
    end
  end

  path '/api/v1/task_templates/{task_template_id}/task_instances/{date}' do
    post 'Смена статуса или перенос времени конкретного дня' do
      tags 'Состояния Экземпляров'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :task_template_id, in: :path, type: :integer, description: 'ID шаблона задачи'
      parameter name: :date, in: :path, type: :string, description: 'Дата дня (YYYY-MM-DD)'
      parameter name: :task_instance, in: :body, schema: {
        type: :object,
        properties: {
          status: { type: :string, example: 'completed' },
          custom_time: { type: :string, example: '15:30', nullable: true }
        },
        required: [ 'status' ]
      }

      response '200', 'Статус дня успешно изменен (Экземпляр оторван)' do
        schema type: :object,
        properties: {
          id: { type: :integer },
          task_template_id: { type: :integer },
          date: { type: :string },
          status: { type: :string },
          custom_time: { type: :string, nullable: true }
        }
        run_test!
      end
    end
  end
end
