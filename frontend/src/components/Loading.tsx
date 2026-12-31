export function PageSkeleton() {
  return (
    <div className="page-skeleton" aria-label="Loading">
      <div className="skeleton-title skeleton" />
      <div className="skeleton-grid">
        {[1, 2, 3, 4].map((item) => <div className="skeleton-card skeleton" key={item} />)}
      </div>
      <div className="skeleton-table skeleton" />
    </div>
  )
}

export function EmptyState({ title, message }: { title: string; message: string }) {
  return (
    <div className="empty-state">
      <strong>{title}</strong>
      <span>{message}</span>
    </div>
  )
}
