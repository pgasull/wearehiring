FactoryBot.define do
  factory :tagging do
    association :job
    association :tag
  end
end
