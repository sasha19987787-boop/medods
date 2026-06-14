FactoryBot.define do
  factory :task_template do
    title { "Обход" }
    description { "Проверить состояние пациентов" }
    recurrence_type { 1 }
    recurrence_params { { "every_n_days" => 1 } } # Строковые ключи
    start_date { Date.new(2026, 6, 1) }
    end_date { nil }
  end
end
