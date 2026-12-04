import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  scrollAfterSubmit(event) {
    if (!event.detail.success) return

    requestAnimationFrame(() => {
      const target = document.querySelector("[data-partner-stage]")

      if (target) {
        const headerHeight = document.querySelector("header")?.offsetHeight || 0
        const margin = 12 // ヘッダー下の余白（px）
        const top = target.getBoundingClientRect().top + window.scrollY - headerHeight - margin

        window.scrollTo({ top: Math.max(0, top), behavior: "smooth" })
      } else {
        window.scrollTo({ top: 0, behavior: "smooth" })
      }
    })
  }
}