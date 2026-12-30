class SalaryRevision < ApplicationRecord
  belongs_to :employee
  belongs_to :fx_rate, foreign_key: :currency, primary_key: :currency,
             inverse_of: :salary_revisions, optional: true

  validates :reason, :changed_at, presence: true
  validates :old_salary, :new_salary, :old_salary_usd, :new_salary_usd,
            numericality: { greater_than: 0 }, allow_nil: true
  validate :currency_must_exist_in_fx_rates

  before_update :raise_immutable_error
  before_destroy :raise_immutable_error

  private

  def currency_must_exist_in_fx_rates
    return if currency.blank?

    errors.add(:currency, "must exist in fx_rates") unless FxRate.exists?(currency:)
  end

  def raise_immutable_error
    raise ActiveRecord::ReadOnlyRecord, "salary revisions are immutable"
  end
end
