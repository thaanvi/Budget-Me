import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "toggle", "messages", "input", "send", "prompts"]
  static values = { messageUrl: String, transactionUrl: String }

  toggle() {
    const opening = this.panelTarget.hidden
    this.panelTarget.hidden = !opening
    this.toggleTarget.setAttribute("aria-expanded", opening)
    if (opening) this.inputTarget.focus()
  }

  prompt(event) {
    this.inputTarget.value = event.currentTarget.textContent.trim()
    this.send()
  }

  async send(event) {
    event?.preventDefault()
    const message = this.inputTarget.value.trim()
    if (!message || this.sendTarget.disabled) return

    this.addMessage(message, "user")
    this.inputTarget.value = ""
    this.setLoading(true)

    try {
      const response = await this.post(this.messageUrlValue, { message })
      this.addMessage(response.message, "bot", response.draft)
    } catch (error) {
      this.addMessage(error.message, "error")
    } finally {
      this.setLoading(false)
    }
  }

  async confirm(event) {
    const button = event.currentTarget
    button.disabled = true
    try {
      const payload = JSON.parse(button.dataset.draft)
      const sourceMessage = payload.source_message
      delete payload.category_name
      delete payload.source_message
      const response = await this.post(this.transactionUrlValue, { transaction: payload, source_message: sourceMessage })
      button.closest(".assistant-draft").replaceWith(this.messageElement(response.message, "success"))
    } catch (error) {
      button.disabled = false
      this.addMessage(error.message, "error")
    }
  }

  addMessage(text, type, draft) {
    this.messagesTarget.append(this.messageElement(text, type))
    if (draft) this.messagesTarget.append(this.draftElement(draft))
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  messageElement(text, type) {
    const element = document.createElement("div")
    element.className = `assistant-message ${type}`
    element.textContent = text
    return element
  }

  draftElement(draft) {
    const element = document.createElement("div")
    element.className = "assistant-draft"
    const summary = document.createElement("div")
    summary.innerHTML = `<strong>${this.escape(draft.description)}</strong><span>$${this.escape(draft.amount)} · ${this.escape(draft.category_name)} · ${this.escape(draft.occurred_on)}</span>`
    const button = document.createElement("button")
    button.type = "button"
    button.textContent = "Confirm and save"
    button.dataset.action = "assistant#confirm"
    button.dataset.draft = JSON.stringify(draft)
    element.append(summary, button)
    return element
  }

  async post(url, body) {
    const response = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "Accept": "application/json", "X-CSRF-Token": document.querySelector("meta[name=csrf-token]").content },
      body: JSON.stringify(body)
    })
    const data = await response.json()
    if (!response.ok) throw new Error(data.message || "The assistant could not complete that request.")
    return data
  }

  setLoading(loading) {
    this.sendTarget.disabled = loading
    this.inputTarget.disabled = loading
  }

  escape(value) {
    const element = document.createElement("span")
    element.textContent = value
    return element.innerHTML
  }
}
