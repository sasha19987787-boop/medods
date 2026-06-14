FactoryBot.define do
  factory :tag do
    sequence(:name) { |n| "кастомный_тег_#{n}" }
  end
end
