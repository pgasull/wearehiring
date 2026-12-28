FactoryBot.define do
  factory :job_price do
    name { 'Basic' }
    internal_name { 'basic' }
    value { 0 }
    value_with_taxes { 0 }
  end
end
