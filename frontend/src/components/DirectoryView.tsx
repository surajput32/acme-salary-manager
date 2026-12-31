import { useEffect, useState } from 'react'
import { AlertCircle, Search, SlidersHorizontal, X } from 'lucide-react'
import { getEmployees, getFilters } from '../api/client'
import type { Employee, EmployeeListResponse, FilterValues } from '../api/types'
import { useDebouncedValue } from '../hooks/useDebouncedValue'
import EmployeeDrawer from './EmployeeDrawer'
import EmployeeTable from './EmployeeTable'
import Pagination from './Pagination'
import { EmptyState, PageSkeleton } from './Loading'

type SortColumn = 'full_name' | 'country' | 'department' | 'level' | 'salary_usd' | 'hired_on'

interface Props {
  refreshKey: number
  onSalarySaved: () => void
}

export default function DirectoryView({ refreshKey, onSalarySaved }: Props) {
  const [filters, setFilters] = useState<FilterValues | null>(null)
  const [employees, setEmployees] = useState<EmployeeListResponse | null>(null)
  const [query, setQuery] = useState('')
  const debouncedQuery = useDebouncedValue(query, 300)
  const [country, setCountry] = useState('')
  const [department, setDepartment] = useState('')
  const [level, setLevel] = useState('')
  const [currency, setCurrency] = useState('')
  const [page, setPage] = useState(1)
  const [sortColumn, setSortColumn] = useState<SortColumn>('full_name')
  const [sortDirection, setSortDirection] = useState<'asc' | 'desc'>('asc')
  const [selectedId, setSelectedId] = useState<number | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    getFilters().then(setFilters).catch((err: Error) => setError(err.message))
  }, [])

  useEffect(() => {
    let active = true
    getEmployees({
      page,
      per_page: 25,
      q: debouncedQuery,
      country,
      department,
      level,
      currency,
      sort: `${sortColumn} ${sortDirection}`,
    })
      .then((result) => active && setEmployees(result))
      .catch((err: Error) => active && setError(err.message))
      .finally(() => active && setLoading(false))
    return () => { active = false }
  }, [debouncedQuery, country, department, level, currency, page, sortColumn, sortDirection, refreshKey])

  const changeSort = (column: SortColumn) => {
    if (column === sortColumn) setSortDirection((value) => value === 'asc' ? 'desc' : 'asc')
    else {
      setSortColumn(column)
      setSortDirection('asc')
    }
    setPage(1)
  }

  const clearFilters = () => {
    setQuery('')
    setCountry('')
    setDepartment('')
    setLevel('')
    setCurrency('')
    setPage(1)
  }

  const hasFilters = Boolean(query || country || department || level || currency)

  return (
    <div className="page">
      <div className="page-heading">
        <div><span className="eyebrow">People & compensation</span><h1>Employee Directory</h1></div>
        {employees && <span className="count-pill">{employees.meta.total_count.toLocaleString()} employees</span>}
      </div>

      <section className="toolbar">
        <label className="search-box">
          <Search size={18} />
          <input value={query} onChange={(event) => { setQuery(event.target.value); setPage(1) }} placeholder="Search name, email, or employee code" />
        </label>
        <div className="filter-row">
          <SlidersHorizontal size={18} />
          <select value={country} onChange={(event) => { setCountry(event.target.value); setPage(1) }}>
            <option value="">All countries</option>
            {filters?.countries.map((value) => <option key={value}>{value}</option>)}
          </select>
          <select value={department} onChange={(event) => { setDepartment(event.target.value); setPage(1) }}>
            <option value="">All departments</option>
            {filters?.departments.map((value) => <option key={value}>{value}</option>)}
          </select>
          <select value={level} onChange={(event) => { setLevel(event.target.value); setPage(1) }}>
            <option value="">All levels</option>
            {filters?.levels.map((value) => <option key={value}>{value}</option>)}
          </select>
          <select value={currency} onChange={(event) => { setCurrency(event.target.value); setPage(1) }}>
            <option value="">All currencies</option>
            {filters?.currencies.map((value) => <option key={value}>{value}</option>)}
          </select>
          {hasFilters && <button className="clear-button" onClick={clearFilters}><X size={16} /> Clear</button>}
        </div>
      </section>

      {error && <div className="error-banner"><AlertCircle size={18} /> {error}</div>}
      {loading && <PageSkeleton />}
      {!loading && employees?.data.length === 0 && (
        <EmptyState title="No employees found" message="Try changing your search or filters." />
      )}
      {!loading && employees && employees.data.length > 0 && (
        <>
          <EmployeeTable
            employees={employees.data}
            sortColumn={sortColumn}
            sortDirection={sortDirection}
            onSort={changeSort}
            onSelect={(employee: Employee) => setSelectedId(employee.id)}
          />
          <Pagination meta={employees.meta} onPageChange={setPage} />
        </>
      )}

      {selectedId && (
        <EmployeeDrawer
          employeeId={selectedId}
          onClose={() => setSelectedId(null)}
          onSaved={() => {
            onSalarySaved()
            setSelectedId(null)
          }}
        />
      )}
    </div>
  )
}
