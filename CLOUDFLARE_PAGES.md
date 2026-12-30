# Cloudflare Pages Development Preview

Both frontends are prepared as separate Cloudflare Pages projects.

| App | Root directory | Build command | Output directory |
| --- | --- | --- | --- |
| Customer | `customer` | `npm run build` | `dist` |
| Admin | `admin` | `npm run build` | `dist` |

Required environment variables for each project:

- `VITE_SUPABASE_URL=https://qexxppmcgthnluddhzoj.supabase.co`
- `VITE_SUPABASE_PUBLISHABLE_KEY=<publishable-key>`

The publishable key must be configured in Cloudflare Pages project settings, never committed to Git. `_redirects` files provide SPA fallback routing. GitHub integration and actual deployment remain approval-gated.
