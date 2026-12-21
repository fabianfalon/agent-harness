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
