class FxRate < ApplicationRecord
  has_many :employees, foreign_key: :currency, primary_key: :currency,
           inverse_of: :fx_rate, dependent: :restrict_with_exception
  has_many :salary_revisions, foreign_key: :currency, primary_key: :currency,
           inverse_of: :fx_rate, dependent: :restrict_with_exception

  validates :currency, presence: true, uniqueness: true
  validates :rate_to_usd, presence: true, numericality: { greater_than: 0 }
end
