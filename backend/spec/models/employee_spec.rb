require "rails_helper"

RSpec.describe Employee, type: :model do
  subject(:employee) { build(:employee) }

  it "calculates salary_usd from the static FX rate" do
    create(:fx_rate, currency: "INR", rate_to_usd: 0.012)
    employee.currency = "INR"
    employee.annual_base_salary = 1_000_000

    expect(employee).to be_valid
    expect(employee.salary_usd).to eq(BigDecimal("12000.0"))
  end

  it "rejects a non-positive annual salary" do
    employee.annual_base_salary = 0
    expect(employee).not_to be_valid
  end

  it "rejects an annual salary above database precision" do
    employee.annual_base_salary = BigDecimal("1000000000000.00")
    expect(employee).not_to be_valid
    expect(employee.errors[:annual_base_salary]).to include(
      "must be less than or equal to 999999999999.99"
    )
  end

  it "rejects a converted USD salary above database precision" do
    create(:fx_rate, currency: "GBP", rate_to_usd: 1.27)
    employee.currency = "GBP"
    employee.annual_base_salary = BigDecimal("999999999999.99")

    expect(employee).not_to be_valid
    expect(employee.errors[:annual_base_salary]).to include(
      "is too large for this currency conversion"
    )
  end

  it "requires an annual base salary" do
    employee.annual_base_salary = nil

    expect(employee).not_to be_valid
    expect(employee.errors[:annual_base_salary]).to include("can't be blank")
  end

  it "rejects a currency absent from fx_rates" do
    employee.currency = "XYZ"
    expect(employee).not_to be_valid
    expect(employee.errors[:currency]).to include("must exist in fx_rates")
  end

  it "recalculates salary_usd before save" do
    create(:fx_rate, currency: "GBP", rate_to_usd: 1.27)
    employee.currency = "GBP"
    employee.annual_base_salary = 50_000
    employee.save!
    employee.salary_usd = 1
    employee.save!

    expect(employee.reload.salary_usd).to eq(BigDecimal("63500.0"))
  end
end
