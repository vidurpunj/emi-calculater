import { Controller } from "@hotwired/stimulus"

// Shows and hides a year's monthly rows in the repayment schedule.
export default class extends Controller {
  static targets = ["button", "row"]

  toggle() {
    const expanded = this.buttonTarget.getAttribute("aria-expanded") !== "true"
    this.buttonTarget.setAttribute("aria-expanded", expanded)
    this.rowTargets.forEach((row) => { row.hidden = !expanded })
  }
}
