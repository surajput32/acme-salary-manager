import type {
  AnalyticsResponse,
  Employee,
  EmployeeDetail,
  EmployeeListResponse,
  EmployeeQueryParams,
  FilterValues,
} from './types'

const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:3000/api/v1').replace(/\/$/, '')

export class ApiError extends Error {
  status: number
  errors: string[]

  constructor(message: string, status: number, errors: string[] = []) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.errors = errors
  }
}

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...init?.headers,
    },
  })
  const body = await response.json().catch(() => ({}))
  if (!response.ok) {
    const errors = Array.isArray(body.errors) ? body.errors : body.error ? [body.error] : []
    throw new ApiError(errors.join(', ') || `Request failed (${response.status})`, response.status, errors)
  }
  return body as T
}

export function getEmployees(params: EmployeeQueryParams): Promise<EmployeeListResponse> {
  const search = new URLSearchParams()
  Object.entries(params).forEach(([key, value]) => {
    if (value !== undefined && value !== '') search.set(key, String(value))
  })
  return request(`/employees?${search.toString()}`)
}

export function getFilters(): Promise<FilterValues> {
  return request('/filters')
}

export function getEmployee(id: number): Promise<EmployeeDetail> {
  return request(`/employees/${id}`)
}

export function updateEmployeeSalary(
  id: number,
  annual_base_salary: number,
  reason: string,
): Promise<Employee> {
  return request(`/employees/${id}/salary`, {
    method: 'PATCH',
    body: JSON.stringify({ annual_base_salary, reason }),
  })
}

export function getAnalytics(params: Record<string, string>): Promise<AnalyticsResponse> {
  const search = new URLSearchParams(params)
  return request(`/analytics/summary?${search.toString()}`)
}
