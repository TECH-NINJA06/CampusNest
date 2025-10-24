export const auth = {
  setToken(token: string) {
    localStorage.setItem("token", token)
  },

  getToken(): string | null {
    return localStorage.getItem("token")
  },

  removeToken() {
    localStorage.removeItem("token")
  },

  isAuthenticated(): boolean {
    return !!this.getToken()
  },

  setAdmin(admin: unknown) {
    localStorage.setItem("admin", JSON.stringify(admin))
  },

  getAdmin() {
    const admin = localStorage.getItem("admin")
    return admin ? JSON.parse(admin) : null
  },

  logout() {
    this.removeToken()
    localStorage.removeItem("admin")
  },
}