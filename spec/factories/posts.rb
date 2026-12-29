FactoryBot.define do
  factory :post do
    title { Faker::Job.title }
    description { Faker::Lorem.paragraph }
    image { Faker::Avatar.image }
    custom_url { "test-post-#{SecureRandom.hex(4)}" }
  end
end
