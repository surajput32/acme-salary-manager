import { Bar, BarChart, CartesianGrid, Legend, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import type { AnalyticsBreakdown } from '../api/types'
import { formatCurrency, numberValue } from '../utils/format'

interface Props {
  title: string
  data: AnalyticsBreakdown[]
  groupKey: 'country' | 'department' | 'level'
}

export default function AnalyticsChart({ title, data, groupKey }: Props) {
  const chartData = data.map((row) => ({
    name: row[groupKey] ?? '',
    average: numberValue(row.avg_salary_usd),
    payroll: numberValue(row.payroll_usd),
  }))

  return (
    <article className="chart-card">
      <h2>{title}</h2>
      <div className="chart-wrap">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={chartData} margin={{ top: 12, right: 8, left: 8, bottom: 28 }}>
            <CartesianGrid strokeDasharray="3 3" vertical={false} />
            <XAxis dataKey="name" tick={{ fontSize: 11 }} interval={0} angle={-18} textAnchor="end" />
            <YAxis tickFormatter={(value) => `$${Math.round(Number(value) / 1000)}k`} tick={{ fontSize: 11 }} />
            <Tooltip formatter={(value) => formatCurrency(Number(value))} />
            <Legend />
            <Bar dataKey="average" name="Average salary" fill="#4f46e5" radius={[4, 4, 0, 0]} />
            <Bar dataKey="payroll" name="Total payroll" fill="#14b8a6" radius={[4, 4, 0, 0]} />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </article>
  )
}
