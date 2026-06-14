class Tag < ApplicationRecord
  SYSTEM_TAGS = %w[Отчетность операции звонок].freeze

  has_many :task_template_tags, dependent: :destroy
  has_many :task_templates, through: :task_template_tags

  validates :name, presence: true, uniqueness: true

  before_destroy :decline_system_tag_modification
  before_update :decline_system_tag_modification

  private

  def decline_system_tag_modification
    if SYSTEM_TAGS.include?(name_in_database) || SYSTEM_TAGS.include?(name)
      errors.add(:base, "Системные теги ('отчетность', 'операции', 'звонок') нельзя изменять или удалять.")
      throw :abort
    end
  end
end
