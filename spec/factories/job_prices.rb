FactoryBot.define do
  factory :job_price do
    name { 'Free' }
    internal_name { 'free' }
    value { 0 }
    value_with_taxes { 0 }
  end
end
