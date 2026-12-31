import { History } from 'lucide-react'
import type { SalaryRevision } from '../api/types'
import { formatCurrency, formatDate } from '../utils/format'

export default function SalaryRevisionTimeline({ revisions }: { revisions: SalaryRevision[] }) {
  return (
    <section className="revision-section">
      <h3><History size={18} /> Salary Revision History</h3>
      {revisions.length === 0 && <div className="empty-inline">No salary revisions yet.</div>}
      <div className="timeline">
        {revisions.map((revision) => (
          <article className="timeline-item" key={revision.id}>
            <div className="timeline-dot" />
            <div>
              <div className="timeline-head">
                <strong>{formatCurrency(revision.new_salary, revision.currency ?? 'USD')}</strong>
                <span>{formatDate(revision.created_at)}</span>
              </div>
              <p>{revision.reason}</p>
              <div className="timeline-meta">
                <span>From {formatCurrency(revision.old_salary, revision.currency ?? 'USD')}</span>
                <span>USD: {formatCurrency(revision.old_salary_usd)} → {formatCurrency(revision.new_salary_usd)}</span>
              </div>
            </div>
          </article>
        ))}
      </div>
    </section>
  )
}
