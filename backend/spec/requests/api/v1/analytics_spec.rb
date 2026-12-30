require "rails_helper"

RSpec.describe "Api::V1::Analytics", type: :request do
  describe "GET /api/v1/analytics/summary" do
    before do
      create(:employee, employee_code: "EMP-000001", country: "Canada", department: "Engineering", level: "L3",
             annual_base_salary: 100_000)
      create(:employee, employee_code: "EMP-000002", country: "Canada", department: "Engineering", level: "L4",
             annual_base_salary: 200_000)
      create(:employee, employee_code: "EMP-000003", country: "United States", department: "Finance", level: "L2",
             annual_base_salary: 300_000)
    end

    it "calculates organization totals, median, and grouped breakdowns" do
      get "/api/v1/analytics/summary"

      body = JSON.parse(response.body)
      expect(body["data"]).to include(
        "total_headcount" => 3,
        "total_payroll_usd" => "600000.0",
        "avg_salary_usd" => "200000.0",
        "min_salary_usd" => "100000.0",
        "max_salary_usd" => "300000.0",
        "median_salary_usd" => 200_000.0
      )
      expect(body["breakdowns"]["country"].map { |row| row["country"] }).to eq([ "Canada", "United States" ])
      expect(body["breakdowns"]["department"].map { |row| row["department"] }).to eq([ "Engineering", "Finance" ])
      expect(body["breakdowns"]["level"].map { |row| row["level"] }).to eq([ "L2", "L3", "L4" ])
    end

    it "applies filters to analytics" do
      get "/api/v1/analytics/summary", params: { country: "Canada" }

      body = JSON.parse(response.body)
      expect(body["data"]["total_headcount"]).to eq(2)
      expect(body["data"]["total_payroll_usd"]).to eq("300000.0")
      expect(body["data"]["median_salary_usd"]).to eq(150_000.0)
    end
  end
end
