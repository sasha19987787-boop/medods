require 'rails_helper'
require Rails.root.join('spec', 'support', 'json_helpers')

RSpec.describe "Api::V1::TaskTemplates", type: :request do
  # Глобальные переменные, видимые во всех тестах файла
  let(:base_date) { Date.new(2026, 6, 1) }

  let!(:template) do
    TaskTemplate.create!(
      title: "Ежедневный обход палаты",
      recurrence_type: :daily,
      recurrence_params: { "every_n_days" => 1 },
      start_date: base_date
    )
  end

  describe "GET /api/v1/task_templates/instances" do
    it "возвращает сгенерированную сетку задач с кодом 200 OK" do
      get "/api/v1/task_templates/instances", params: {
        start_date: "2026-06-01",
        end_date: "2026-06-03"
      }

      expect(response).to have_http_status(:ok)
      expect(json_response.size).to eq(3)
      expect(json_response.first[:status]).to eq("pending")
      expect(json_response.first[:title]).to eq("Ежедневный обход палаты")
    end

    it "возвращает ошибку 400 Bad Request, если параметры дат не переданы" do
      get "/api/v1/task_templates/instances", params: { start_date: "" }

      expect(response).to have_http_status(:bad_request)
      expect(json_response[:error]).to eq("Параметры start_date и end_date обязательны")
    end

    it "успешно фильтрует сгенерированные задачи по статусу" do
      template.task_instances.create!(date: Date.new(2026, 6, 2), status: :completed)

      get "/api/v1/task_templates/instances", params: {
        start_date: "2026-06-01",
        end_date: "2026-06-03",
        status: "completed"
      }

      expect(response).to have_http_status(:ok)
      expect(json_response.size).to eq(1)
      expect(json_response.first[:date]).to eq("2026-06-02")
      expect(json_response.first[:status]).to eq("completed")
    end
  end

  describe "POST /api/v1/task_templates" do
    let(:valid_params) do
      {
        task_template: {
          title: "Еженедельная инвентаризация",
          description: "Проверить медикаменты в шкафу А",
          recurrence_type: "daily",
          start_date: "2026-06-01",
          recurrence_params: { every_n_days: 7 },
          tags: [ "операции", "новый_кастомный_тег" ]
        }
      }
    end

    it "успешно создает шаблон задачи и привязывает теги" do
      expect {
        post "/api/v1/task_templates", params: valid_params, as: :json
      }.to change(TaskTemplate, :count).by(1)

      expect(response).to have_http_status(:created)
      expect(json_response[:title]).to eq("Еженедельная инвентаризация")

      tag_names = json_response[:tags].map { |t| t[:name] }
      expect(tag_names).to include("операции", "новый_кастомный_тег")
    end

    it "возвращает ошибку 422, если переданы невалидные параметры" do
      invalid_params = { task_template: { title: "" } }

      post "/api/v1/task_templates", params: invalid_params, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      # Исправлено на стандартную английскую локализацию Rails по умолчанию
      expect(json_response[:errors]).to include("Title can't be blank")
    end
  end

  describe "PATCH /api/v1/task_templates/:id" do
    it "успешно обновляет данные шаблона и перезаписывает теги" do
      update_params = {
        task_template: {
          title: "Обновленный обход",
          tags: [ "звонок" ]
        }
      }

      patch "/api/v1/task_templates/#{template.id}", params: update_params, as: :json

      expect(response).to have_http_status(:ok)
      expect(json_response[:title]).to eq("Обновленный обход")

      tag_names = json_response[:tags].map { |t| t[:name] }
      expect(tag_names).to eq([ "звонок" ])
    end
  end

  describe "DELETE /api/v1/task_templates/:id" do
    it "удаляет шаблон задачи и возвращает код 204 No Content" do
      expect {
        delete "/api/v1/task_templates/#{template.id}"
      }.to change(TaskTemplate, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end

  describe "POST /api/v1/task_templates/:task_template_id/task_instances/:date" do
    it "создает физическую запись дня при первом переключении статуса" do
      expect {
        post "/api/v1/task_templates/#{template.id}/task_instances/2026-06-02",
             params: { task_instance: { status: "completed" } },
             as: :json
      }.to change(TaskInstance, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(json_response[:status]).to eq("completed")
      expect(json_response[:date]).to eq("2026-06-02")
    end

    it "обновляет статус существующего дня при повторном запросе" do
      # Создаем изначальный день в базе данных
      template.task_instances.create!(date: "2026-06-02", status: "completed")

      # Делаем повторный запрос на изменение статуса
      post "/api/v1/task_templates/#{template.id}/task_instances/2026-06-02",
           params: { task_instance: { status: "cancelled" } },
           as: :json

      expect(response).to have_http_status(:ok)
      expect(json_response[:status]).to eq("cancelled")
    end

    it "поддерживает бонусную задачу: перенос времени (отрыв экземпляра)" do
      post "/api/v1/task_templates/#{template.id}/task_instances/2026-06-02",
           params: { task_instance: { status: "rescheduled", custom_time: "15:30" } },
           as: :json

      expect(response).to have_http_status(:ok)
      expect(json_response[:status]).to eq("rescheduled")
      expect(json_response[:custom_time]).to include("15:30")
    end
  end
end
