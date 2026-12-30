require "rails_helper"

RSpec.describe SalaryRevision, type: :model do
  subject(:revision) { build(:salary_revision) }

  it "is valid with optional salary values" do
    revision.old_salary = nil
    revision.old_salary_usd = nil
    expect(revision).to be_valid
  end

  it "rejects a non-positive salary" do
    revision.new_salary = 0
    expect(revision).not_to be_valid
  end

  it "rejects a currency absent from fx_rates" do
    revision.currency = "XYZ"
    expect(revision).not_to be_valid
  end

  it "cannot be updated or destroyed" do
    revision.save!
    expect { revision.update!(reason: "Changed") }.to raise_error(ActiveRecord::ReadOnlyRecord)
    expect { revision.destroy! }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end
end
