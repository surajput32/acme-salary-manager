export type NumericValue = number | string

export interface Employee {
  id: number
  employee_code: string
  full_name: string
  email: string
  country: string
  department: string
  job_title: string
  level: string
  currency: string
  annual_base_salary: NumericValue
  salary_usd: NumericValue
  hired_on: string
  created_at: string
  updated_at: string
}

export interface SalaryRevision {
  id: number
  employee_id: number
  old_salary: NumericValue | null
  new_salary: NumericValue | null
  old_salary_usd: NumericValue | null
  new_salary_usd: NumericValue | null
  currency: string | null
  reason: string
  created_at: string
  updated_at: string
}

export interface EmployeeDetail extends Employee {
  salary_revisions: SalaryRevision[]
}

export interface EmployeeListResponse {
  data: Employee[]
  meta: {
    page: number
    per_page: number
    total_count: number
    total_pages: number
  }
}

export interface FilterValues {
  countries: string[]
  departments: string[]
  levels: string[]
  currencies: string[]
}

export interface AnalyticsSummary {
  total_headcount: number
  total_payroll_usd: NumericValue
  avg_salary_usd: NumericValue
  min_salary_usd: NumericValue
  max_salary_usd: NumericValue
  median_salary_usd: NumericValue
}

export interface AnalyticsBreakdown {
  country?: string
  department?: string
  level?: string
  headcount: number
  payroll_usd: NumericValue
  avg_salary_usd: NumericValue
  min_salary_usd: NumericValue
  max_salary_usd: NumericValue
  median_salary_usd: NumericValue
}

export interface AnalyticsResponse {
  data: AnalyticsSummary
  breakdowns: {
    country: AnalyticsBreakdown[]
    department: AnalyticsBreakdown[]
    level: AnalyticsBreakdown[]
  }
}

export interface EmployeeQueryParams {
  page?: number
  per_page?: number
  q?: string
  country?: string
  department?: string
  level?: string
  currency?: string
  sort?: string
}
