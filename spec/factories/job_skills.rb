FactoryBot.define do
  factory :job_skill do
    association :job
    association :skill
  end
end
