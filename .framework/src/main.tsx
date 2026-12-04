import React from 'react'
import ReactDOM from 'react-dom/client'
import { BrowserRouter } from 'react-router-dom'
import { QueryClient, QueryClientProvider } from '@tanstack/react-query'
import App from './App'
import { AuthProvider } from './contexts/AuthContext'
import { registerApiInvalidator } from './lib/api'
import './index.css'

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      retry: 1,
      refetchOnWindowFocus: false,
      // Data younger than 30 s mounts from cache with no network call;
      // older data shows the cache instantly and revalidates in background.
      // Writes invalidate everything via the apiFetch invalidator (decision 0041).
      staleTime: 30_000,
    },
  },
})

registerApiInvalidator(() => { queryClient.invalidateQueries() })

ReactDOM.createRoot(document.getElementById('root')!).render(
  <QueryClientProvider client={queryClient}>
    <BrowserRouter>
      <AuthProvider>
        <App />
      </AuthProvider>
    </BrowserRouter>
  </QueryClientProvider>,
)
