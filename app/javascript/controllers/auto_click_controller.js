import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // 同じ要素で二度発火しないよう属性を外してから開く
    this.element.removeAttribute("data-controller")
    requestAnimationFrame(() => {
      this.element.click()
    })
  }
}