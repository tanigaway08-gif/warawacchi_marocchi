import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hourSelect", "googleLink", "icsLink"]
  static values = {
    startDate: String,
    repeatCount: Number,
    title: String,
    details: String,
    icsBaseUrl: String
  }

  connect() {
    this.updateLinks()
  }

  updateLinks() {
    const hour = parseInt(this.hourSelectTarget.value, 10)
    const paddedHour = String(hour).padStart(2, "0")

    // Googleカレンダー用URLを再生成（15分間の予定・毎日繰り返し）
    const startDt = `${this.startDateValue}T${paddedHour}0000`
    const endDt = `${this.startDateValue}T${paddedHour}1500`

    const params = new URLSearchParams({
      action: "TEMPLATE",
      text: this.titleValue,
      dates: `${startDt}/${endDt}`,
      ctz: "Asia/Tokyo",
      recur: `RRULE:FREQ=DAILY;COUNT=${this.repeatCountValue}`,
      details: this.detailsValue
    })

    this.googleLinkTarget.href = `https://calendar.google.com/calendar/render?${params.toString()}`

    // .ics ダウンロード用URLを再生成
    const separator = this.icsBaseUrlValue.includes("?") ? "&" : "?"
    this.icsLinkTarget.href = `${this.icsBaseUrlValue}${separator}hour=${hour}`
  }
}