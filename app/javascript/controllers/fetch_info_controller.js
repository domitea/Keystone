import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "spinner"]

  connect() {
    // button_to generates a form; listen for form submission
    this.element.addEventListener("submit", () => this.showSpinner())
    // Also catch link clicks with data-turbo-method (edit, delete)
    this.element.querySelectorAll("[data-turbo-method]").forEach(el => {
      el.addEventListener("click", () => this.showSpinner())
    })
  }

  showSpinner() {
    if (this.hasButtonTarget) this.buttonTarget.disabled = true
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.remove("hidden")
  }
}
