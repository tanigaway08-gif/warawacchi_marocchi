import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["bar", "value", "deltaBadge"]
  static values = {
    from: Number,
    to: Number,
    animate: Boolean
  }

  connect() {
    if (!this.animateValue || this.fromValue === this.toValue) {
      this.renderScore(this.toValue)
      return
    }

    // 報告前の位置から開始し、少し間を置いて滑らかに変動させる
    this.renderScore(this.fromValue)

    setTimeout(() => {
      this.animateGauge(this.fromValue, this.toValue, 950)
    }, 250)
  }

  animateGauge(start, end, duration) {
    const startTime = performance.now()
    const diff = end - start

    const step = (now) => {
      const elapsed = now - startTime
      const progress = Math.min(elapsed / duration, 1)
      // easeOutCubic
      const eased = 1 - Math.pow(1 - progress, 3)
      const current = Math.round(start + diff * eased)

      this.renderScore(current)

      if (progress < 1) {
        requestAnimationFrame(step)
      } else {
        this.renderScore(end)
        this.showDeltaEffect(diff)
      }
    }

    requestAnimationFrame(step)
  }

  renderScore(score) {
    const clamped = Math.max(0, Math.min(100, score))
    if (this.hasBarTarget) {
      this.barTarget.style.width = `${clamped}%`
    }
    if (this.hasValueTarget) {
      this.valueTarget.textContent = `${clamped} / 100`
    }
  }

  showDeltaEffect(diff) {
    if (!this.hasDeltaBadgeTarget) return

    this.deltaBadgeTarget.classList.remove("hidden")
    if (diff > 0) {
      this.deltaBadgeTarget.textContent = "怒り上昇！"
      this.deltaBadgeTarget.className = "inline-block px-2 py-0.5 text-xs font-bold rounded bg-red-600 text-white animate-bounce"
    } else if (diff < 0) {
      this.deltaBadgeTarget.textContent = "機嫌回復！"
      this.deltaBadgeTarget.className = "inline-block px-2 py-0.5 text-xs font-bold rounded bg-emerald-600 text-white animate-bounce"
    }
  }
}