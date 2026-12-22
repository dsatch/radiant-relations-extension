import { Controller } from "@hotwired/stimulus"

// The rows of selects in a Relations page part: adds a row, and removes one.
export default class extends Controller {
  static targets = ["row", "blank", "add"]

  add() {
    this.addTarget.before(this.blankTarget.content.cloneNode(true))
    this.rowTargets.at(-1).querySelector("select").focus()
  }

  remove(event) {
    event.currentTarget.closest("[data-relations-target~=row]").remove()
    this.addTarget.querySelector("button").focus()
  }
}
