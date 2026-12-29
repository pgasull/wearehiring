FactoryBot.define do
  factory :job_price do
    initialize_with { JobPrice.find_or_initialize_by(internal_name: 'free') }

    name { 'Free' }
    internal_name { 'free' }
    value { 0 }
    value_with_taxes { 0 }
  end
end
