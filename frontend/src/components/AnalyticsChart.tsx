import { Bar, BarChart, CartesianGrid, ResponsiveContainer, Tooltip, XAxis, YAxis } from 'recharts'
import type { AnalyticsBreakdown } from '../api/types'
import { formatCurrency, numberValue } from '../utils/format'

interface Props {
  title: string
  data: AnalyticsBreakdown[]
  groupKey: 'country' | 'department' | 'level'
}

export default function AnalyticsChart({ title, data, groupKey }: Props) {
  const shortNames: Record<string, string> = {
    "United States": "US",
    "United Kingdom": "UK",
    "Human Resources": "HR",
    "Engineering": "Eng",
    "Operations": "Ops",
    "Marketing": "Mktg",
    "Finance": "Fin",
    "Sales": "Sales",
    "Germany": "Germany",
    "Singapore": "Singapore",
    "Canada": "Canada",
    "India": "India"
  }
  const chartData = data.map((row) => ({
    fullName: row[groupKey] ?? '',
    shortName: shortNames[row[groupKey] ?? ''] ?? row[groupKey] ?? '',
    average: numberValue(row.avg_salary_usd),
    payroll: numberValue(row.payroll_usd),
  }))

  return (
    <article className="chart-card">
      <h2>{title}</h2>
      <div className="chart-wrap">
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={chartData} margin={{ top: 8, right: 8, left: 10, bottom: 8 }}>
            <CartesianGrid strokeDasharray="3 3" vertical={false} />
            <XAxis
              dataKey="shortName"
              tick={{ fontSize: 10 }}
              interval={0}
              angle={-35}
              textAnchor="end"
              height={55}
            />
            <YAxis
              tickFormatter={(value) => `$${Math.round(Number(value) / 1000)}k`}
              tick={{ fontSize: 10 }}
              width={52}
            />
            <Tooltip
              labelFormatter={(label) => chartData.find((row) => row.shortName === label)?.fullName ?? String(label)}
              formatter={(value) => formatCurrency(Number(value))}
            />
            <Bar dataKey="average" name="Average salary" fill="#4f46e5" radius={[4, 4, 0, 0]} />
            <Bar dataKey="payroll" name="Total payroll" fill="#14b8a6" radius={[4, 4, 0, 0]} />
          </BarChart>
        </ResponsiveContainer>
      </div>
    </article>
  )
}
