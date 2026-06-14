class TaskTemplate < ApplicationRecord
  has_many :task_instances, dependent: :destroy
  has_many :task_template_tags, dependent: :destroy
  has_many :tags, through: :task_template_tags

  # Чистый Integer Enum для максимальной производительности в Postgres
  enum :recurrence_type, {
    single: 0,
    daily: 1,
    monthly: 2,
    specific_dates: 3,
    parity: 4
  }, default: :single

  validates :title, presence: true
  validates :start_date, presence: true
  validates :recurrence_type, presence: true
  validate :validate_recurrence_params

  private

  def validate_recurrence_params
    return if recurrence_params.nil?
    params = recurrence_params.with_indifferent_access

    case recurrence_type.to_s
    when "daily"
      unless params["every_n_days"].is_a?(Integer) && params["every_n_days"] > 0
        errors.add(:recurrence_params, "должны содержать 'every_n_days' больше 0")
      end
    when "monthly"
      day = params["day_of_month"].to_i
      unless day >= 1 && day <= 31
        errors.add(:recurrence_params, "должны содержать 'day_of_month' от 1 до 31")
      end
    when "specific_dates"
      unless params["dates"].is_a?(Array) && params["dates"].any?
        errors.add(:recurrence_params, "должны содержать массив 'dates'")
      end
    when "parity"
      unless %w[even odd].include?(params["kind"])
        errors.add(:recurrence_params, "должны содержать 'kind' со значением 'even' или 'odd'")
      end
    end
  end
end
