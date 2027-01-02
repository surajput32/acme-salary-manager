import { useEffect, useMemo, useState } from 'react'
import { AlertCircle, DollarSign, Users, TrendingUp, Activity } from 'lucide-react'
import { getAnalytics } from '../api/client'
import type { AnalyticsResponse } from '../api/types'
import { formatCurrency, formatNumber } from '../utils/format'
import AnalyticsChart from './AnalyticsChart'
import { EmptyState, PageSkeleton } from './Loading'

export default function AnalyticsView({ refreshKey }: { refreshKey: number }) {
  const [data, setData] = useState<AnalyticsResponse | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true
    getAnalytics({})
      .then((result) => active && setData(result))
      .catch((err: Error) => active && setError(err.message))
      .finally(() => active && setLoading(false))
    return () => { active = false }
  }, [refreshKey])

  const kpis = useMemo(() => {
    if (!data) return []
    const summary = data.data
    return [
      { label: 'Total Headcount', value: formatNumber(summary.total_headcount), icon: Users, tone: 'blue' },
      { label: 'Total Payroll', value: formatCurrency(summary.total_payroll_usd), icon: DollarSign, tone: 'green' },
      { label: 'Average Salary', value: formatCurrency(summary.avg_salary_usd), icon: TrendingUp, tone: 'purple' },
      { label: 'Median Salary', value: formatCurrency(summary.median_salary_usd), icon: Activity, tone: 'amber' },
      {
        label: 'Min / Max Range',
        value: `${formatCurrency(summary.min_salary_usd)} – ${formatCurrency(summary.max_salary_usd)}`,
        icon: DollarSign,
        tone: 'slate',
      },
    ]
  }, [data])

  if (loading) return <PageSkeleton />
  if (error) return <div className="error-banner"><AlertCircle size={18} /> {error}</div>
  if (!data || data.data.total_headcount === 0) {
    return <EmptyState title="No analytics available" message="Add employees to see compensation insights." />
  }

  return (
    <div className="page">
      <div className="page-heading">
        <div><span className="eyebrow">Organization overview</span></div>
      </div>
      <section className="kpi-grid">
        {kpis.map(({ label, value, icon: Icon, tone }) => (
          <article className="kpi-card" key={label}>
            <div className={`kpi-icon ${tone}`}><Icon size={20} /></div>
            <span>{label}</span>
            <strong>{value}</strong>
          </article>
        ))}
      </section>
      <div className="chart-legend" aria-label="Chart series">
        <span><i className="average-dot" /> Average salary</span>
        <span><i className="payroll-dot" /> Total payroll</span>
      </div>
      <section className="chart-grid">
        <AnalyticsChart title="Average & payroll by country" data={data.breakdowns.country} groupKey="country" />
        <AnalyticsChart title="Average & payroll by department" data={data.breakdowns.department} groupKey="department" />
        <AnalyticsChart title="Average & payroll by level" data={data.breakdowns.level} groupKey="level" />
      </section>
      <div className="analytics-note">All payroll values are normalized to USD using static FX rates.</div>
    </div>
  )
}
