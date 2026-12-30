FactoryBot.define do
  factory :employee do
    sequence(:employee_code) { |n| "EMP-#{n.to_s.rjust(6, '0')}" }
    full_name { "Alex Example" }
    sequence(:email) { |n| "alex#{n}@acme.example" }
    country { "United States" }
    department { "Engineering" }
    job_title { "Software Engineer" }
    level { "L3" }
    currency { "USD" }
    annual_base_salary { 100_000 }
    hired_on { Date.new(2024, 1, 15) }

    after(:build) do |employee|
      FxRate.find_or_create_by!(currency: employee.currency) { |rate| rate.rate_to_usd = 1.0 }
    end
  end
end
