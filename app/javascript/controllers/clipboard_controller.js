import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]

  async copy() {
    const text = this.extractText()
    if (!text) return

    let copied = false

    // 1. HTTPS / localhost 環境なら Clipboard API を優先使用
    if (navigator.clipboard && window.isSecureContext) {
      try {
        await navigator.clipboard.writeText(text)
        copied = true
      } catch (_error) {
        copied = false
      }
    }

    // 2. 失敗時・HTTP環境・アプリ内ブラウザ向けフォールバック（iOS Safari 対応）
    if (!copied) {
      copied = this.fallbackCopy(text)
    }

    this.showFeedback(copied)
  }

  extractText() {
    if (!this.hasSourceTarget) return ""
    const el = this.sourceTarget
    return "value" in el ? el.value : el.textContent
  }

  fallbackCopy(text) {
    const textarea = document.createElement("textarea")
    textarea.value = text

    // iOS でズームやスクロール飛びを防ぎつつ、選択可能な状態にする
    textarea.style.position = "fixed"
    textarea.style.top = "0"
    textarea.style.left = "0"
    textarea.style.width = "2em"
    textarea.style.height = "2em"
    textarea.style.padding = "0"
    textarea.style.border = "none"
    textarea.style.outline = "none"
    textarea.style.boxShadow = "none"
    textarea.style.background = "transparent"
    textarea.style.opacity = "0"
    textarea.style.fontSize = "16px"
    textarea.setAttribute("aria-hidden", "true")

    document.body.appendChild(textarea)

    let succeeded = false
    try {
      textarea.focus({ preventScroll: true })
      textarea.select()
      // iOS Safari では select() だけだと選択されないため setSelectionRange が必須
      textarea.setSelectionRange(0, text.length)
      succeeded = document.execCommand("copy")
    } catch (_error) {
      succeeded = false
    } finally {
      document.body.removeChild(textarea)
    }

    return succeeded
  }

  showFeedback(copied) {
    if (!this.hasButtonTarget) return

    const button = this.buttonTarget
    if (!button.dataset.originalLabel) {
      button.dataset.originalLabel = button.innerHTML
    }

    clearTimeout(this.resetTimer)
    button.textContent = copied ? "✅ コピーしました！" : "⚠️ コピーに失敗しました"

    this.resetTimer = setTimeout(() => {
      button.innerHTML = button.dataset.originalLabel
    }, 2000)
  }
}