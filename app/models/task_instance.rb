class TaskInstance < ApplicationRecord
  belongs_to :task_template


  enum :status, {
    pending: 0,
    completed: 1,
    cancelled: 2,
    rescheduled: 3
  }, default: :pending

  validates :date, presence: true
  validates :status, presence: true
  validates :task_template_id, uniqueness: { scope: :date, message: "Already exists" }
end
