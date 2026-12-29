FactoryBot.define do
  factory :comment do
    association :post
    name { Faker::Name.name }
    comment { Faker::Lorem.sentence }
  end
end
