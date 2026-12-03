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

    // startDateValue（YYYYMMDD）を JST として解釈し、スマホアプリでも日時ズレしない UTC（Z付き）へ変換
    const normalizedDate = this.normalizeDate(this.startDateValue)
    const startTime = new Date(`${normalizedDate}T${paddedHour}:00:00+09:00`)
    const endTime = new Date(startTime.getTime() + 15 * 60 * 1000)

    const startDt = this.formatUtcDateTime(startTime)
    const endDt = this.formatUtcDateTime(endTime)

    const params = new URLSearchParams({
      action: "TEMPLATE",
      text: this.titleValue,
      dates: `${startDt}/${endDt}`,
      ctz: "Asia/Tokyo",
      recur: `RRULE:FREQ=DAILY;COUNT=${this.repeatCountValue}`,
      details: this.detailsValue
    })

    // calendar.google.com だとスマホアプリへ強制遷移して recur が無視されやすいため www.google.com を使用
    this.googleLinkTarget.href = `https://www.google.com/calendar/render?${params.toString()}`

    // .ics ダウンロード用URLを再生成
    const separator = this.icsBaseUrlValue.includes("?") ? "&" : "?"
    this.icsLinkTarget.href = `${this.icsBaseUrlValue}${separator}hour=${hour}`
  }

  normalizeDate(raw) {
    const digits = String(raw).replace(/\D/g, "")
    return `${digits.slice(0, 4)}-${digits.slice(4, 6)}-${digits.slice(6, 8)}`
  }

  formatUtcDateTime(date) {
    const pad = (n) => String(n).padStart(2, "0")
    return (
      date.getUTCFullYear() +
      pad(date.getUTCMonth() + 1) +
      pad(date.getUTCDate()) +
      "T" +
      pad(date.getUTCHours()) +
      pad(date.getUTCMinutes()) +
      pad(date.getUTCSeconds()) +
      "Z"
    )
  }
}