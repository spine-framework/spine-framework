import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import path from 'path'

// css.postcss must reference postcss.config.cjs — the .js filename does not exist on disk.

// Vite config for Spine - assembled src as working root
export default defineConfig({
  plugins: [
    react(),
    {
      name: 'spa-fallback-first',
      configureServer(server) {
        // Runs before Vite's transform middleware. Browser navigation to an
        // app route like /demo would otherwise resolve to demo/index.tsx
        // (directory index) and be served as a JS module instead of the SPA.
        server.middlewares.use((req, _res, next) => {
          const accept = req.headers.accept || ''
          const pathname = (req.url || '').split('?')[0]
          if (
            req.method === 'GET' &&
            accept.includes('text/html') &&
            !/\.[a-zA-Z0-9]+$/.test(pathname)
          ) {
            req.url = '/index.html'
          }
          next()
        })
      },
    },
  ],

  // Root directory for the assembled app
  root: path.resolve(__dirname, '../.assembled/src'),

  // Public directory for static files copied to dist
  // Only spine.config.json is exposed publicly from project root
  publicDir: path.resolve(__dirname, '../public'),
  
  // Build configuration
  build: {
    outDir: path.resolve(__dirname, '../dist'),
    emptyOutDir: true,
    rollupOptions: {
      output: {
        manualChunks: {
          // Always needed: React + router
          'vendor-react': ['react', 'react-dom', 'react-router-dom'],
          // Always needed: Supabase client
          'vendor-supabase': ['@supabase/supabase-js'],
          // Class/style utilities — tiny, always needed
          'vendor-style': ['clsx', 'tailwind-merge', 'class-variance-authority'],
          // NOT in manualChunks: lucide-react, marked, dompurify, tiptap, radix-ui.
          // lucide-react must stay out of a named chunk — putting it in
          // manualChunks pulls every dynamic icon module into an eager chunk
          // (~990 KB). With no manualChunks entry, named imports land in the
          // chunk that imports them (~1–2 KB each) and dynamic icon modules
          // stay in their own lazy chunks, loaded on demand only.
          // marked/dompurify/tiptap/radix-ui are only imported through lazy()
          // boundaries — Rollup splits them automatically and does not
          // modulepreload them on page load.
        },
      },
    },
  },
  
  // Development server
  server: {
    port: 3001,
    host: true,
    allowedHosts: true,
    fs: {
      // Allow serving files from framework, custom, and assembled for app loading
      allow: [
        path.resolve(__dirname, '../.assembled'),
        path.resolve(__dirname, '../.framework'),
        path.resolve(__dirname, '../custom'),
        path.resolve(__dirname, '../node_modules'),
      ]
    },
    proxy: {
      '/api': {
        target: 'http://localhost:8888',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api\//, '/.netlify/functions/'),
      }
    }
  },
  
  // Resolve paths
  resolve: {
    alias: {
      '@': path.resolve(__dirname, '../.assembled/src'),
      '@shared': path.resolve(__dirname, '../.framework/functions/_shared'),
      '@core': path.resolve(__dirname, '../.assembled/src'),
      '@custom': path.resolve(__dirname, '../custom/apps'),
      '@domain': path.resolve(__dirname, '../custom/shared')
    }
  },
  
  // Environment variables
  define: {},
  
  // Environment directory (project root for .env files)
  envDir: path.resolve(__dirname, '..'),
  
  // PostCSS configuration (file on disk is postcss.config.cjs — must match exactly)
  css: {
    postcss: path.resolve(__dirname, 'postcss.config.cjs'),
  },
})
