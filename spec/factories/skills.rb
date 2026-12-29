FactoryBot.define do
  factory :skill do
    sequence(:name) { |n| "Skill #{n}" }
    sequence(:internal_name) { |n| "skill-#{n}" }
  end
end
