FactoryBot.define do
  factory :user do
    name { Faker::Name.first_name }
    email { Faker::Internet.unique.email }
    picture_url { Faker::Internet.url }
    profile_url { Faker::Internet.url }
    password { "password123" }
    confirmed_at { Time.current }
    stripe_id { "ch_1GNHkYAHewiMFJ6ipCLLEPTu" }
    card_brand { "Visa" }
    card_last4 { "4242" }
    card_exp_month { "4" }
    card_exp_year { "2028" }

    trait :admin do
      user_type do
        UserType.find_or_create_by!(internal_name: "admin") { |type| type.name = "Admin" }
      end
    end

    trait :candidate do
      user_type do
        UserType.find_or_create_by!(internal_name: "candidate") { |type| type.name = "Candidate" }
      end
    end

    trait :company do
      user_type do
        UserType.find_or_create_by!(internal_name: "company") { |type| type.name = "Company" }
      end
    end
  end
end
