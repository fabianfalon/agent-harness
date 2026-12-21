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
