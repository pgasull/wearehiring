FactoryBot.define do
  factory :user_skill do
    association :user, :candidate
    association :skill
  end
end
