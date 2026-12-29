# frozen_string_literal: true

FactoryBot.define do
  factory :user_type do
    sequence(:internal_name) { |n| "user-type-#{n}" }
    sequence(:name) { |n| "User type #{n}" }

    trait :admin_type do
      internal_name { "admin" }
      name { "Admin" }
    end

    trait :candidate_type do
      internal_name { "candidate" }
      name { "Candidate" }
    end

    trait :company_type do
      internal_name { "company" }
      name { "Company" }
    end
  end
end
