import { ChevronLeft, ChevronRight } from 'lucide-react'
import type { EmployeeListResponse } from '../api/types'

export default function Pagination({
  meta,
  onPageChange,
}: {
  meta: EmployeeListResponse['meta']
  onPageChange: (page: number) => void
}) {
  const start = (meta.page - 1) * meta.per_page + 1
  const end = Math.min(meta.page * meta.per_page, meta.total_count)
  return (
    <div className="pagination">
      <span>{meta.total_count.toLocaleString()} employees · Showing {start}-{end}</span>
      <div>
        <button disabled={meta.page <= 1} onClick={() => onPageChange(meta.page - 1)}><ChevronLeft size={18} /> Previous</button>
        <span>Page {meta.page} of {Math.max(meta.total_pages, 1)}</span>
        <button disabled={meta.page >= meta.total_pages} onClick={() => onPageChange(meta.page + 1)}>Next <ChevronRight size={18} /></button>
      </div>
    </div>
  )
}
