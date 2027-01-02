import { useEffect, useState } from 'react'
import type { FormEvent } from 'react'
import { AlertCircle, X } from 'lucide-react'
import { ApiError, getEmployee, updateEmployeeSalary } from '../api/client'
import type { EmployeeDetail } from '../api/types'
import { formatCurrency, formatDate } from '../utils/format'
import SalaryRevisionTimeline from './SalaryRevisionTimeline'

interface Props {
  employeeId: number
  onClose: () => void
  onSaved: () => void
}

const MAX_ANNUAL_BASE_SALARY = 999_999_999_999.99

export default function EmployeeDrawer({ employeeId, onClose, onSaved }: Props) {
  const [employee, setEmployee] = useState<EmployeeDetail | null>(null)
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState('')
  const [salary, setSalary] = useState('')
  const [reason, setReason] = useState('')
  const [validationErrors, setValidationErrors] = useState<string[]>([])

  const loadEmployee = () => {
    setLoading(true)
    getEmployee(employeeId)
      .then((result) => {
        setEmployee(result)
        setSalary(String(result.annual_base_salary))
      })
      .catch((err: Error) => setError(err.message))
      .finally(() => setLoading(false))
  }

  // Loading state starts true; the effect only fetches a newly selected employee.
  // eslint-disable-next-line react-hooks/set-state-in-effect
  useEffect(loadEmployee, [employeeId])

  const saveSalary = async (event: FormEvent) => {
    event.preventDefault()
    const numericSalary = Number(salary)
    if (!Number.isFinite(numericSalary) || numericSalary <= 0 || numericSalary > MAX_ANNUAL_BASE_SALARY) {
      setValidationErrors(["Annual base salary must be greater than 0 and 999999999999.99 or less"])
      return
    }
    setSaving(true)
    setValidationErrors([])
    setError('')
    try {
      await updateEmployeeSalary(employeeId, Number(salary), reason)
      onSaved()
    } catch (err) {
      if (err instanceof ApiError) setValidationErrors(err.errors.length ? err.errors : [err.message])
      else setError(err instanceof Error ? err.message : 'Unable to update salary')
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="drawer-backdrop" onMouseDown={onClose}>
      <aside className="drawer" onMouseDown={(event) => event.stopPropagation()}>
        <div className="drawer-header">
          <div><span className="eyebrow">Employee details</span><h2>{employee?.full_name ?? 'Loading employee'}</h2></div>
          <button className="icon-button" onClick={onClose} aria-label="Close drawer"><X size={22} /></button>
        </div>
        {loading && <div className="drawer-loading skeleton" />}
        {!loading && error && <div className="error-banner"><AlertCircle size={18} /> {error}</div>}
        {!loading && employee && (
          <>
            <div className="detail-grid">
              <div><span>Employee code</span><strong>{employee.employee_code}</strong></div>
              <div><span>Email</span><strong>{employee.email}</strong></div>
              <div><span>Country</span><strong>{employee.country}</strong></div>
              <div><span>Department</span><strong>{employee.department}</strong></div>
              <div><span>Job title</span><strong>{employee.job_title}</strong></div>
              <div><span>Level</span><strong>{employee.level}</strong></div>
              <div><span>Hired on</span><strong>{formatDate(employee.hired_on)}</strong></div>
              <div><span>Currency</span><strong>{employee.currency}</strong></div>
            </div>
            <div className="salary-summary">
              <div><span>Annual base salary</span><strong>{formatCurrency(employee.annual_base_salary, employee.currency)}</strong></div>
              <div><span>USD equivalent</span><strong>{formatCurrency(employee.salary_usd)}</strong></div>
            </div>
            <form className="salary-form" onSubmit={saveSalary}>
              <h3>Update annual base salary</h3>
              <label>New annual base salary ({employee.currency})
                <input
                  type="number"
                  min="0.01"
                  max="999999999999.99"
                  step="0.01"
                  value={salary}
                  onChange={(event) => setSalary(event.target.value)}
                  required
                />
              </label>
              <label>Reason <span>Required</span>
                <textarea value={reason} onChange={(event) => setReason(event.target.value)} required rows={3} placeholder="e.g. Annual compensation review" />
              </label>
              {validationErrors.length > 0 && (
                <div className="validation-errors">{validationErrors.map((message) => <div key={message}>{message}</div>)}</div>
              )}
              <button className="primary-button" disabled={saving || !salary || !reason.trim()}>
                {saving ? 'Saving...' : 'Save salary update'}
              </button>
            </form>
            <SalaryRevisionTimeline revisions={employee.salary_revisions} />
          </>
        )}
      </aside>
    </div>
  )
}
