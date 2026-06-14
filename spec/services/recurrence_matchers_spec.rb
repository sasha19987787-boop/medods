require 'rails_helper'

RSpec.describe RecurrenceMatchers do
  describe '.matches_rule?' do
    it 'правильно рассчитывает ежедневную периодичность (каждый 2-й день)' do
      template = build(:task_template, recurrence_type: :daily, recurrence_params: { "every_n_days" => 2 }, start_date: Date.parse("2026-06-01"))

      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-01"))).to build_match_status(true)  # День старта
      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-02"))).to build_match_status(false) # Пропуск
      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-03"))).to build_match_status(true)  # Шаг 2
    end

    it 'правильно рассчитывает чётные и нечётные дни месяца' do
      template = build(:task_template, recurrence_type: :parity, recurrence_params: { "kind" => "even" })

      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-14"))).to build_match_status(true)  # 14 число — чётное
      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-15"))).to build_match_status(false) # 15 число — нечётное
    end

    it 'правильно распределяет ежемесячные задачи с защитой от коротких месяцев' do
      template = build(:task_template, recurrence_type: :monthly, recurrence_params: { "day_of_month" => 31 })

      # В июне 30 дней, задача на 31-е число должна выпасть на 30-е июня
      expect(RecurrenceMatchers.matches_rule?(template, Date.parse("2026-06-30"))).to build_match_status(true)
    end
  end

  # Маленький хелпер для читаемости булевых результатов в стиле rspec
  def build_match_status(expected_value)
    eq(expected_value)
  end
end
