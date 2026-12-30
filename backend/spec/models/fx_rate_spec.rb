require "rails_helper"

RSpec.describe FxRate, type: :model do
  subject(:fx_rate) { build(:fx_rate, currency: "USD", rate_to_usd: 1.0) }

  it "is valid" do
    expect(fx_rate).to be_valid
  end

  it "requires a positive USD rate" do
    fx_rate.rate_to_usd = 0
    expect(fx_rate).not_to be_valid
  end

  it "requires a unique currency" do
    create(:fx_rate, currency: "USD", rate_to_usd: 1.0)
    expect(fx_rate).not_to be_valid
  end
end
