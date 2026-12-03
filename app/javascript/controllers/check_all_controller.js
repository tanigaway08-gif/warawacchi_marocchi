import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "button"]

  connect() {
    this.sync()
  }

  toggle() {
    const enabledBoxes = this.checkboxTargets.filter((box) => !box.disabled)
    if (enabledBoxes.length === 0) return

    const allChecked = enabledBoxes.every((box) => box.checked)
    enabledBoxes.forEach((box) => {
      box.checked = !allChecked
    })
    this.sync()
  }

  sync() {
    if (!this.hasButtonTarget) return

    const enabledBoxes = this.checkboxTargets.filter((box) => !box.disabled)
    const allChecked = enabledBoxes.length > 0 && enabledBoxes.every((box) => box.checked)
    this.buttonTarget.textContent = allChecked ? "チェックをすべて外す" : "すべてにチェック"
  }
}