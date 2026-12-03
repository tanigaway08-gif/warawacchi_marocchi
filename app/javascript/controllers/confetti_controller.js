import { Controller } from "@hotwired/stimulus"
import confetti from "canvas-confetti"

export default class extends Controller {
  connect() {
    this.scrollToTop()
    this.launch()
  }

  scrollToTop() {
    window.scrollTo({ top: 0, left: 0, behavior: "instant" })

    // Turboの描画・スクロール復元が直後に走っても上端を維持する
    requestAnimationFrame(() => {
      window.scrollTo({ top: 0, left: 0, behavior: "instant" })
    })
  }

  launch() {
    const colors = ["#f9a8d4", "#f472b6", "#fde047", "#ffffff", "#c084fc"]
    const end = Date.now() + 2600

    const frame = () => {
      confetti({
        particleCount: 4,
        angle: 60,
        spread: 58,
        origin: { x: 0, y: 0.65 },
        colors: colors
      })
      confetti({
        particleCount: 4,
        angle: 120,
        spread: 58,
        origin: { x: 1, y: 0.65 },
        colors: colors
      })

      if (Date.now() < end) {
        requestAnimationFrame(frame)
      }
    }

    frame()
  }
}