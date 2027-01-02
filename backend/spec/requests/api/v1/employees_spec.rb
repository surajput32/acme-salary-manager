require "rails_helper"

RSpec.describe "Api::V1::Employees", type: :request do
  describe "GET /api/v1/employees" do
    before do
      create(:employee, employee_code: "EMP-000001", full_name: "Zara Jones", email: "zara@example.test",
             country: "Canada", department: "Finance", level: "L4", annual_base_salary: 90_000)
      create(:employee, employee_code: "EMP-000002", full_name: "Aaron Smith", email: "aaron@example.test",
             country: "United States", department: "Engineering", level: "L3", annual_base_salary: 120_000)
      create(:employee, employee_code: "EMP-000003", full_name: "Maya Chen", email: "maya@example.test",
             country: "Canada", department: "Engineering", level: "L5", annual_base_salary: 150_000)
    end

    it "paginates with defaults and requested page size" do
      get "/api/v1/employees", params: { page: 2, per_page: 2 }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["meta"]).to include(
        "page" => 2, "per_page" => 2, "total_count" => 3, "total_pages" => 2
      )
    end

    it "searches and filters employees" do
      get "/api/v1/employees", params: {
        q: "maya", country: "Canada", department: "Engineering",
        level: "L5", currency: "USD", min_salary_usd: 140_000, max_salary_usd: 160_000
      }

      body = JSON.parse(response.body)
      expect(body["data"].map { |row| row["employee_code"] }).to eq([ "EMP-000003" ])
    end

    it "sorts only whitelisted columns and defaults invalid sorts" do
      get "/api/v1/employees", params: { sort: "salary_usd desc" }
      expect(JSON.parse(response.body)["data"].map { |row| row["employee_code"] })
        .to eq(%w[EMP-000003 EMP-000002 EMP-000001])

      get "/api/v1/employees", params: { sort: "email desc" }
      expect(JSON.parse(response.body)["data"].map { |row| row["full_name"] })
        .to eq([ "Aaron Smith", "Maya Chen", "Zara Jones" ])
    end
  end

  describe "GET /api/v1/employees/:id" do
    it "returns details with revisions newest-first" do
      employee = create(:employee)
      create(:salary_revision, employee:, reason: "Old", created_at: 2.days.ago)
      create(:salary_revision, employee:, reason: "New", created_at: 1.day.ago)

      get "/api/v1/employees/#{employee.id}"

      body = JSON.parse(response.body)
      expect(body["salary_revisions"].map { |revision| revision["reason"] }).to eq([ "New", "Old" ])
    end
  end

  describe "PATCH /api/v1/employees/:id/salary" do
    it "updates salary and atomically creates an audit revision" do
      employee = create(:employee, annual_base_salary: 100_000)

      patch "/api/v1/employees/#{employee.id}/salary",
            params: { annual_base_salary: 125_000, reason: "Annual review" }, as: :json

      expect(response).to have_http_status(:ok)
      employee.reload
      revision = employee.salary_revisions.first
      expect(employee.annual_base_salary).to eq(BigDecimal("125000.0"))
      expect(employee.salary_usd).to eq(BigDecimal("125000.0"))
      expect(revision).to have_attributes(
        old_salary: BigDecimal("100000.0"),
        new_salary: BigDecimal("125000.0"),
        old_salary_usd: BigDecimal("100000.0"),
        new_salary_usd: BigDecimal("125000.0"),
        currency: "USD",
        reason: "Annual review"
      )
    end

    it "rolls back salary and audit creation for invalid input" do
      employee = create(:employee, annual_base_salary: 100_000)

      patch "/api/v1/employees/#{employee.id}/salary",
            params: { annual_base_salary: 0, reason: "Invalid" }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(employee.reload.annual_base_salary).to eq(BigDecimal("100000.0"))
      expect(employee.salary_revisions.count).to eq(0)
    end

    it "returns clean validation errors for blank reason" do
      employee = create(:employee)

      patch "/api/v1/employees/#{employee.id}/salary",
            params: { annual_base_salary: 120_000, reason: "   " }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).to include("Reason can't be blank")
    end

    it "returns a readable 422 for salary above database precision" do
      employee = create(:employee)

      patch "/api/v1/employees/#{employee.id}/salary",
            params: { annual_base_salary: "1000000000000.00", reason: "Large update" }, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      expect(JSON.parse(response.body)["errors"]).to include(
        "Annual base salary must be less than or equal to 999999999999.99"
      )
    end
  end
end
