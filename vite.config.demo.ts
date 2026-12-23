import path from 'node:path'
import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'

/**
 * Build de DEMONSTRACAO: troca o cliente Supabase por um mock com dados
 * ficticios e auto-hospeda as fontes. Nao use para producao.
 */
export default defineConfig({
  plugins: [react()],
  root: path.resolve(__dirname, 'demo'),
  publicDir: false,
  resolve: {
    alias: [
      { find: '@/lib/supabase', replacement: path.resolve(__dirname, './demo/mock-supabase.ts') },
      { find: '@', replacement: path.resolve(__dirname, './src') },
    ],
  },
  build: {
    outDir: path.resolve(__dirname, 'dist-demo'),
    emptyOutDir: true,
  },
})
