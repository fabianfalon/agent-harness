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
