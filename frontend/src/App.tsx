import { useState } from 'react'
import { BarChart3, Users } from 'lucide-react'
import AnalyticsView from './components/AnalyticsView'
import DirectoryView from './components/DirectoryView'
import './App.css'

type View = 'directory' | 'analytics'

function App() {
  const [view, setView] = useState<View>('directory')
  const [analyticsRefreshKey, setAnalyticsRefreshKey] = useState(0)
  const [directoryRefreshKey, setDirectoryRefreshKey] = useState(0)

  const handleSalarySaved = () => {
    setAnalyticsRefreshKey((key) => key + 1)
    setDirectoryRefreshKey((key) => key + 1)
  }

  return (
    <div className="app-shell">
      <header className="topbar">
        <div className="brand">
          <div className="brand-mark">A</div>
          <div>
            <strong>ACME</strong>
            <span>Salary Manager</span>
          </div>
        </div>
        <nav className="nav-tabs" aria-label="Primary navigation">
          <button className={view === 'directory' ? 'active' : ''} onClick={() => setView('directory')}>
            <Users size={18} /> Directory
          </button>
          <button className={view === 'analytics' ? 'active' : ''} onClick={() => setView('analytics')}>
            <BarChart3 size={18} /> Analytics
          </button>
        </nav>
      </header>

      <main>
        {view === 'directory' ? (
          <DirectoryView refreshKey={directoryRefreshKey} onSalarySaved={handleSalarySaved} />
        ) : (
          <AnalyticsView refreshKey={analyticsRefreshKey} />
        )}
      </main>
    </div>
  )
}

export default App
