# Frontend scaffold

Write these files under `frontend/` only when frontend was requested.
Read `docs/frontend/vue-best-practices.md` and `docs/frontend/vue-router-guards.md` first.
Before writing, replace every `<project_name>` with the real project name.
Create the empty directories `frontend/src/assets/`, `frontend/src/components/`, `frontend/src/composables/`, and `frontend/public/`.

## FRONTEND FILES

Read `docs/frontend/vue-best-practices.md` and `docs/frontend/vue-router-guards.md` before generating frontend files.

### `frontend/package.json`

Exact versions, no `^` or `~` (OWASP A03). Uses pnpm.

```json
{
  "name": "<project_name>-frontend",
  "private": true,
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vue-tsc && vite build",
    "preview": "vite preview",
    "type-check": "vue-tsc --noEmit"
  },
  "dependencies": {
    "@mdi/font": "7.4.47",
    "ofetch": "1.4.1",
    "pinia": "3.0.2",
    "pinia-plugin-persistedstate": "4.3.0",
    "vue": "3.5.14",
    "vue-router": "4.5.1",
    "vuetify": "3.8.6"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "5.2.4",
    "@vue/tsconfig": "0.7.0",
    "sass": "1.89.0",
    "typescript": "5.8.3",
    "vite": "6.3.5",
    "vite-plugin-vuetify": "2.0.4",
    "vue-tsc": "2.2.10"
  }
}
```

No `axios`. HTTP calls go through `ofetch` — native fetch wrapper with no CVE history.

### `frontend/vite.config.ts`

```typescript
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import vuetify from 'vite-plugin-vuetify'
import { fileURLToPath, URL } from 'node:url'

export default defineConfig({
  plugins: [
    vue(),
    vuetify({ autoImport: true }),  // tree-shaking: only ships components actually used
  ],
  resolve: {
    alias: {
      '@': fileURLToPath(new URL('./src', import.meta.url)),
    },
  },
  server: {
    host: '0.0.0.0',
    port: 3000,
    proxy: {
      '/api': {
        target: 'http://localhost:8000',
        changeOrigin: true,
      },
    },
  },
  build: {
    target: 'esnext',
    sourcemap: false,
    minify: 'esbuild',
    rollupOptions: {
      output: {
        manualChunks: {
          vue: ['vue', 'vue-router', 'pinia'],
          vuetify: ['vuetify'],
        },
      },
    },
  },
})
```

### `frontend/tsconfig.json`

```json
{
  "files": [],
  "references": [{ "path": "./tsconfig.app.json" }]
}
```

### `frontend/tsconfig.app.json`

```json
{
  "extends": "@vue/tsconfig/tsconfig.dom.json",
  "compilerOptions": {
    "baseUrl": ".",
    "paths": { "@/*": ["./src/*"] },
    "strict": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true
  },
  "include": ["src/**/*", "src/**/*.vue"]
}
```

### `frontend/index.html`

```html
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title><project_name></title>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
```

### `frontend/.env.example`

```env
VITE_API_URL=/api
```

### `frontend/.gitignore`

```
node_modules/
dist/
.env
*.local
.pnpm-debug.log*
```

### `frontend/.dockerignore`

```
.git/
node_modules/
dist/
.env
*.local
.pnpm-debug.log*
```

### `frontend/Dockerfile`

Development only — the frontend is deployed via Cloudflare Pages, which runs `pnpm build` in its own CI pipeline and serves the static bundle from its CDN. This Dockerfile is only used for local development via docker-compose.

```dockerfile
FROM node:22-alpine

WORKDIR /app

ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"
RUN corepack enable

COPY package.json pnpm-lock.yaml ./
# BuildKit cache mount: pnpm store persists across builds but is NOT in the image
RUN --mount=type=cache,id=pnpm,target=/root/.local/share/pnpm/store \
    pnpm install --frozen-lockfile

COPY . .

EXPOSE 3000
# No non-root user: node_modules named volume causes permission issues with non-root in dev
CMD ["pnpm", "dev", "--host", "0.0.0.0"]
```

### `frontend/src/main.ts`

```typescript
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import piniaPersistedstate from 'pinia-plugin-persistedstate'
import App from './App.vue'
import router from './router'
import vuetify from './plugins/vuetify'

const app = createApp(App)
const pinia = createPinia()
pinia.use(piniaPersistedstate)

app.use(pinia)
app.use(router)
app.use(vuetify)

app.mount('#app')
```

### `frontend/src/App.vue`

```vue
<script setup lang="ts">
</script>

<template>
  <v-app>
    <router-view />
  </v-app>
</template>
```

### `frontend/src/plugins/vuetify.ts`

```typescript
import 'vuetify/styles'
import '@mdi/font/css/materialdesignicons.css'
import { createVuetify } from 'vuetify'

export default createVuetify({
  theme: {
    defaultTheme: 'light',
  },
})
```

### `frontend/src/services/apiClient.ts`

`ofetch` instance with auth header injection, token refresh, and 401 redirect. No axios.

```typescript
import { ofetch } from 'ofetch'

export const apiClient = ofetch.create({
  baseURL: import.meta.env.VITE_API_URL ?? '/api',

  async onRequest({ options }) {
    const token = localStorage.getItem('access_token')
    if (token) {
      if (!(options.headers instanceof Headers)) {
        options.headers = new Headers(options.headers as HeadersInit)
      }
      options.headers.set('Authorization', `Bearer ${token}`)
    }
  },

  async onResponseError({ request, response, options }) {
    if (response.status !== 401) return

    const refreshToken = localStorage.getItem('refresh_token')
    if (!refreshToken) {
      window.location.href = '/login'
      return
    }

    try {
      const { access_token } = await ofetch<{ access_token: string }>('/v1/auth/refresh/', {
        baseURL: import.meta.env.VITE_API_URL ?? '/api',
        method: 'POST',
        body: { refresh: refreshToken },
      })
      localStorage.setItem('access_token', access_token)

      if (!(options.headers instanceof Headers)) {
        options.headers = new Headers(options.headers as HeadersInit)
      }
      options.headers.set('Authorization', `Bearer ${access_token}`)
      return ofetch(request, options)
    } catch {
      localStorage.removeItem('access_token')
      localStorage.removeItem('refresh_token')
      window.location.href = '/login'
    }
  },
})
```

### `frontend/src/types/user.ts`

```typescript
export interface User {
  id: number
  email: string
  full_name: string
  is_active: boolean
  roles?: string[]
  created_at: string
  updated_at: string
}

export interface UserCreatePayload {
  email: string
  full_name: string
  password: string
}
```

### `frontend/src/services/auth.service.ts`

```typescript
import { apiClient } from '@/services/apiClient'
import type { User } from '@/types/user'

export const AuthService = {
  async me(): Promise<User> {
    return apiClient<User>('/v1/users/me/')
  },

  async login(email: string, password: string): Promise<User> {
    const { access_token, refresh_token } = await apiClient<{
      access_token: string
      refresh_token: string
    }>('/v1/auth/login/', {
      method: 'POST',
      body: { email, password },
    })
    localStorage.setItem('access_token', access_token)
    localStorage.setItem('refresh_token', refresh_token)
    return apiClient<User>('/v1/users/me/')
  },

  logout(): void {
    localStorage.removeItem('access_token')
    localStorage.removeItem('refresh_token')
  },
}
```

### `frontend/src/stores/auth.store.ts`

Single global `beforeEach` guard reads from this store. See `vue-router-guards.md`.

```typescript
import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { AuthService } from '@/services/auth.service'
import type { User } from '@/types/user'

export const useAuthStore = defineStore('auth', () => {
  const user = ref<User | null>(null)
  const isInitialized = ref(false)

  const isAuthenticated = computed(() => user.value !== null)

  async function initialize(): Promise<void> {
    try {
      user.value = await AuthService.me()
    } catch {
      user.value = null
    } finally {
      isInitialized.value = true
    }
  }

  async function login(email: string, password: string): Promise<void> {
    await AuthService.login(email, password)
    user.value = await AuthService.me()
  }

  function logout(): void {
    AuthService.logout()
    user.value = null
  }

  return { user, isInitialized, isAuthenticated, initialize, login, logout }
}, {
  persist: { paths: ['user'] },
})
```

### `frontend/src/router/index.ts`

Single global guard — never check auth inside components. See `vue-router-guards.md`.

```typescript
import 'vue-router'
import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth.store'

declare module 'vue-router' {
  interface RouteMeta {
    requiresAuth?: boolean
    roles?: string[]
    public?: boolean
  }
}

const routes = [
  {
    path: '/login',
    component: () => import('@/views/LoginPage.vue'),
    meta: { public: true },
  },
  {
    path: '/dashboard',
    component: () => import('@/views/DashboardPage.vue'),
    meta: { requiresAuth: true },
  },
  {
    path: '/403',
    component: () => import('@/views/ForbiddenPage.vue'),
    meta: { public: true },
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/dashboard',
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to) => {
  const authStore = useAuthStore()

  if (!authStore.isInitialized) {
    await authStore.initialize()
  }

  if (to.meta.requiresAuth && !authStore.isAuthenticated) {
    return { path: '/login', query: { redirect: to.fullPath } }
  }

  if (to.meta.roles && !to.meta.roles.some(r => authStore.user?.roles?.includes(r))) {
    return { path: '/403' }
  }
})

export default router
```

### `frontend/src/layouts/DefaultLayout.vue`

Skeleton layout — the actual design comes from Figma.

```vue
<script setup lang="ts">
</script>

<template>
  <v-app-bar>
    <!-- TODO: design in Figma first, then implement here -->
  </v-app-bar>
  <v-main>
    <slot />
  </v-main>
</template>
```

### `frontend/src/views/LoginPage.vue`

```vue
<script setup lang="ts">
</script>

<template>
  <!-- TODO: design in Figma first, then implement here -->
</template>
```

### `frontend/src/views/DashboardPage.vue`

```vue
<script setup lang="ts">
import DefaultLayout from '@/layouts/DefaultLayout.vue'
</script>

<template>
  <DefaultLayout>
    <!-- TODO: design in Figma first, then implement here -->
  </DefaultLayout>
</template>
```

### `frontend/src/views/ForbiddenPage.vue`

```vue
<script setup lang="ts">
</script>

<template>
  <!-- TODO: design in Figma first, then implement here -->
</template>
```
