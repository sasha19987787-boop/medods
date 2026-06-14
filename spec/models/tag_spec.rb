require 'rails_helper'

RSpec.describe Tag, type: :model do
  describe 'защита системных тегов' do
    # Создаем теги напрямую через ActiveRecord без использования фабрики
    let!(:system_tag) { Tag.create!(name: 'операции') }
    let!(:custom_tag) { Tag.create!(name: 'хирургия') }

    it 'запрещает удаление системного тега' do
      expect(system_tag.destroy).to be_falsey
      expect(system_tag.errors[:base]).to include("Системные теги ('отчетность', 'операции', 'звонок') нельзя изменять или удалять.")
    end

    it 'запрещает редактирование системного тега' do
      system_tag.name = 'новые_операции'
      expect(system_tag.save).to be_falsey
    end

    it 'разрешает удаление кастомного тега' do
      expect(custom_tag.destroy).to be_truthy
    end
  end
end
