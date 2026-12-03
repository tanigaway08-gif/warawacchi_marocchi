import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  open(event) {
    const targetId = event.params?.id
    const dialog = this.findDialog(targetId)
    if (!dialog) return

    dialog.classList.remove("hidden")
    dialog.classList.add("flex")
    document.body.classList.add("overflow-hidden")
  }

  close(event) {
    const dialog = event?.currentTarget?.closest("[data-modal-target='dialog']")
    if (dialog) {
      this.hideDialog(dialog)
    } else {
      this.dialogTargets.forEach((d) => this.hideDialog(d))
    }
  }

  backdropClose(event) {
    if (event.target === event.currentTarget) {
      this.hideDialog(event.currentTarget)
    }
  }

  closeWithKeyboard(event) {
    if (event.key === "Escape") {
      this.dialogTargets.forEach((d) => this.hideDialog(d))
    }
  }

  findDialog(id) {
    if (id) {
      return this.dialogTargets.find((d) => d.dataset.modalId === id)
    }
    return this.dialogTargets[0]
  }

  hideDialog(dialog) {
    dialog.classList.add("hidden")
    dialog.classList.remove("flex")

    const anyOpen = this.dialogTargets.some((d) => !d.classList.contains("hidden"))
    if (!anyOpen) {
      document.body.classList.remove("overflow-hidden")
    }
  }
}