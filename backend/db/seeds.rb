FX_RATES = {
  "USD" => 1.0,
  "INR" => 0.012,
  "GBP" => 1.27,
  "EUR" => 1.09,
  "SGD" => 0.74,
  "CAD" => 0.74
}.freeze

COUNTRIES = {
  "United States" => "USD",
  "India" => "INR",
  "United Kingdom" => "GBP",
  "Germany" => "EUR",
  "Singapore" => "SGD",
  "Canada" => "CAD"
}.freeze

DEPARTMENTS = {
  "Engineering" => [ "Software Engineer", "DevOps Engineer", "Engineering Manager" ],
  "Sales" => [ "Account Executive", "Sales Manager", "Sales Operations Analyst" ],
  "Finance" => [ "Financial Analyst", "Accountant", "Finance Manager" ],
  "Human Resources" => [ "HR Business Partner", "Recruiter", "HR Manager" ],
  "Marketing" => [ "Marketing Specialist", "Content Strategist", "Marketing Manager" ],
  "Operations" => [ "Operations Analyst", "Project Manager", "Operations Manager" ]
}.freeze

FIRST_NAMES = %w[Aarav Amelia Arjun Ava Benjamin Chloe Daniel Emma Ethan Grace Henry Liam Maya Noah Olivia Priya Ravi Sofia Theo Zara].freeze
LAST_NAMES = %w[Anderson Brown Chen Clark Davis Garcia Gupta Hernandez Ivanov Johnson King Kumar Lee Lopez Martin Moore Patel Robinson Singh Taylor Thomas Walker Williams Wilson Zhao].freeze
MIDDLE_INITIALS = %w[A B C D E F G H I J K L M N O P Q R S T].freeze
DUPLICATE_NAME_PAIRS = { 0 => 10, 1 => 11, 2 => 12 }.freeze
LEVELS = %w[L1 L2 L3 L4 L5].freeze
LEVEL_MULTIPLIERS = [ 0.7, 0.85, 1.0, 1.25, 1.55 ].freeze
BASE_SALARIES = {
  "Engineering" => 72_000,
  "Sales" => 62_000,
  "Finance" => 58_000,
  "Human Resources" => 55_000,
  "Marketing" => 60_000,
  "Operations" => 57_000
}.freeze

FxRate.upsert_all(
  FX_RATES.map { |currency, rate| { currency:, rate_to_usd: rate } },
  unique_by: :currency,
  update_only: [ :rate_to_usd ]
)

country_names = COUNTRIES.keys
department_names = DEPARTMENTS.keys
timestamp = Time.utc(2026, 1, 1, 0, 0, 0)
employees = 10_000.times.map do |index|
  country = country_names[index % country_names.length]
  currency = COUNTRIES.fetch(country)
  department = department_names[(index * 5 + index / 6) % department_names.length]
  level_index = (index * 3 + index / 10) % LEVELS.length
  level = LEVELS.fetch(level_index)
  job_title = DEPARTMENTS.fetch(department).fetch((index + level_index) % 3)
  name_index = DUPLICATE_NAME_PAIRS.fetch(index, index)
  full_name = "#{FIRST_NAMES.fetch(name_index % FIRST_NAMES.length)} " \
    "#{MIDDLE_INITIALS.fetch((name_index / (FIRST_NAMES.length * LAST_NAMES.length)) % MIDDLE_INITIALS.length)}. " \
    "#{LAST_NAMES.fetch((name_index / FIRST_NAMES.length) % LAST_NAMES.length)}"
  code = "EMP-#{(index + 1).to_s.rjust(6, '0')}"
  annual_salary = (BASE_SALARIES.fetch(department) * LEVEL_MULTIPLIERS.fetch(level_index) *
    (1 + ((index * 37) % 21) / 100.0)).round(2)

  {
    employee_code: code,
    full_name:,
    email: "#{code.downcase}@acme.example",
    country:,
    department:,
    job_title:,
    level:,
    currency:,
    annual_base_salary: annual_salary,
    salary_usd: (annual_salary * FX_RATES.fetch(currency)).round(2),
    hired_on: Date.new(2018 + (index % 8), 1 + (index % 12), 1 + (index % 28)),
    created_at: timestamp,
    updated_at: timestamp
  }
end

employees.each_slice(1_000) do |batch|
  Employee.upsert_all(batch, unique_by: :employee_code, update_only: [ :full_name ])
end
