import { ArrowDown, ArrowUp, ChevronRight } from 'lucide-react'
import type { Employee } from '../api/types'
import { formatCurrency, formatDate } from '../utils/format'

type SortColumn = 'full_name' | 'country' | 'department' | 'level' | 'salary_usd' | 'hired_on'

interface Props {
  employees: Employee[]
  sortColumn: SortColumn
  sortDirection: 'asc' | 'desc'
  onSort: (column: SortColumn) => void
  onSelect: (employee: Employee) => void
}

const columns: { key: SortColumn; label: string }[] = [
  { key: 'full_name', label: 'Employee' },
  { key: 'country', label: 'Country' },
  { key: 'department', label: 'Department' },
  { key: 'level', label: 'Level' },
  { key: 'salary_usd', label: 'Salary (USD)' },
  { key: 'hired_on', label: 'Hired' },
]

export default function EmployeeTable({ employees, sortColumn, sortDirection, onSort, onSelect }: Props) {
  return (
    <div className="table-card">
      <div className="table-scroll">
        <table className="employee-table">
          <colgroup>
            <col className="col-employee" />
            <col className="col-country" />
            <col className="col-department" />
            <col className="col-level" />
            <col className="col-salary" />
            <col className="col-hired" />
            <col className="col-details" />
          </colgroup>
          <thead>
            <tr>
              {columns.map((column) => (
                <th key={column.key}>
                  <button onClick={() => onSort(column.key)}>
                    {column.label}
                    {sortColumn === column.key && (sortDirection === 'asc' ? <ArrowUp size={14} /> : <ArrowDown size={14} />)}
                  </button>
                </th>
              ))}
              <th aria-label="Details" />
            </tr>
          </thead>
          <tbody>
            {employees.map((employee) => (
              <tr key={employee.id} onClick={() => onSelect(employee)}>
                <td>
                  <div className="employee-cell">
                    <div className="avatar">{employee.full_name.split(' ').map((word) => word[0]).slice(0, 2).join('')}</div>
                    <div><strong>{employee.full_name}</strong><span>{employee.email}</span></div>
                  </div>
                </td>
                <td>{employee.country}</td>
                <td>{employee.department}</td>
                <td><span className="level-badge">{employee.level}</span></td>
                <td><strong>{formatCurrency(employee.salary_usd)}</strong><span className="subtext">{employee.currency}</span></td>
                <td>{formatDate(employee.hired_on)}</td>
                <td><ChevronRight size={18} /></td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  )
}
