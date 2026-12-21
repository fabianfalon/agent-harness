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
