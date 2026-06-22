import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, polling: Boolean }

  connect() {
    if (this.pollingValue) {
      this.timer = setInterval(() => this.checkStatus(), 5000)
    }
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  async checkStatus() {
    const response = await fetch(this.urlValue, {
      headers: { Accept: "application/json" }
    })
    if (!response.ok) return

    const data = await response.json()
    if (data.status === "completed" || data.status === "failed") {
      clearInterval(this.timer)
      window.Turbo.visit(window.location.href)
    }
  }
}
