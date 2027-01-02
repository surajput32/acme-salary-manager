class Employee < ApplicationRecord
  MAX_ANNUAL_BASE_SALARY = BigDecimal("999999999999.99")

  belongs_to :fx_rate, foreign_key: :currency, primary_key: :currency,
             inverse_of: :employees
  has_many :salary_revisions, dependent: :restrict_with_exception

  validates :employee_code, :full_name, :email, :country, :department,
            :job_title, :level, :currency, :hired_on, presence: true
  validates :employee_code, :email, uniqueness: true
  validates :annual_base_salary, presence: true,
            numericality: { greater_than: 0, less_than_or_equal_to: MAX_ANNUAL_BASE_SALARY }
  validates :salary_usd, presence: true, numericality: { greater_than: 0 }
  validate :currency_must_exist_in_fx_rates
  validate :converted_salary_must_fit_database_precision

  before_validation :calculate_salary_usd
  before_save :calculate_salary_usd

  private

  def calculate_salary_usd
    rate = FxRate.find_by(currency: currency)&.rate_to_usd
    self.salary_usd = annual_base_salary.present? && rate ? annual_base_salary * rate : nil
  end

  def currency_must_exist_in_fx_rates
    errors.add(:currency, "must exist in fx_rates") if currency.present? && !FxRate.exists?(currency:)
  end

  def converted_salary_must_fit_database_precision
    return unless salary_usd && salary_usd > MAX_ANNUAL_BASE_SALARY

    errors.add(:annual_base_salary, "is too large for this currency conversion")
  end
end
