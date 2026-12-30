FactoryBot.define do
  factory :fx_rate do
    sequence(:currency) { |n| "X#{n}" }
    rate_to_usd { 1.0 }
  end
end
