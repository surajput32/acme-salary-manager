require "rails_helper"

RSpec.describe "Api::V1::Filters", type: :request do
  it "returns distinct valid filter values" do
    create(:employee, country: "Canada", department: "Engineering", level: "L3", currency: "USD")
    create(:employee, country: "United States", department: "Finance", level: "L4", currency: "USD")

    get "/api/v1/filters"

    body = JSON.parse(response.body)
    expect(body).to eq(
      "countries" => [ "Canada", "United States" ],
      "departments" => [ "Engineering", "Finance" ],
      "levels" => [ "L3", "L4" ],
      "currencies" => [ "USD" ]
    )
  end
end
