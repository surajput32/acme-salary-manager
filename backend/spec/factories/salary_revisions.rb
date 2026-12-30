FactoryBot.define do
  factory :salary_revision do
    employee
    old_salary { 100_000 }
    new_salary { 110_000 }
    old_salary_usd { 100_000 }
    new_salary_usd { 110_000 }
    currency { "USD" }
    reason { "Annual review" }
    created_at { Time.utc(2025, 1, 15, 12) }

    after(:build) do |revision|
      FxRate.find_or_create_by!(currency: revision.currency) { |rate| rate.rate_to_usd = 1.0 }
    end
  end
end
