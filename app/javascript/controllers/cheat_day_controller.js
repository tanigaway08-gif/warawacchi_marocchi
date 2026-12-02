import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle", "mealSection", "notice"]

  connect() {
    this.update()
  }

  update() {
    const isCheat = this.hasToggleTarget && this.toggleTarget.checked

    if (this.hasMealSectionTarget) {
      this.mealSectionTarget.classList.toggle("opacity-40", isCheat)
      this.mealSectionTarget.classList.toggle("pointer-events-none", isCheat)
    }

    if (this.hasNoticeTarget) {
      this.noticeTarget.classList.toggle("hidden", !isCheat)
    }
  }
}