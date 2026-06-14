require 'rails_helper'

RSpec.describe TaskGeneratorService do
  let(:start_date) { Date.new(2026, 6, 1) }
  let(:end_date) { Date.new(2026, 6, 3) }

  before(:each) do
    TaskTemplate.destroy_all
    @template = TaskTemplate.create!(
      title: "Обход",
      recurrence_type: :daily,
      recurrence_params: { "every_n_days" => 1 },
      start_date: start_date
    )
  end

  it 'генерирует виртуальную сетку задач в рамках указанного временного окна' do
    service = TaskGeneratorService.new(start_date: start_date, end_date: end_date)
    result = service.call

    expect(result.size).to eq(3)
    expect(result.first[:status]).to eq("pending")
    expect(result.first[:title]).to eq("Обход")
  end

  it 'подставляет реальный статус из БД, если для этого дня создано изменение' do
    # Создаем инстанс на второй день (2 июня)
    @template.task_instances.create!(date: Date.new(2026, 6, 2), status: :completed)

    service = TaskGeneratorService.new(start_date: start_date, end_date: end_date)
    result = service.call

    expect(result.size).to eq(3)
    expect(result.first[:status]).to eq("pending")
    expect(result.second[:status]).to eq("completed")
    expect(result.last[:status]).to eq("pending")
  end
end
