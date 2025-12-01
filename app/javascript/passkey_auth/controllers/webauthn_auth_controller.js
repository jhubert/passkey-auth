import { Controller } from "@hotwired/stimulus";
import { authenticate } from "../lib/passkey";

export default class extends Controller {
  static values = { callbackUrl: String };

  connect() {
    this.abortController = null;
  }

  async submit(event) {
    event.preventDefault();

    // Cancel any in-flight attempt
    this.abortController?.abort();
    this.abortController = new AbortController();

    try {
      const result = await authenticate({
        authUrl: this.element.action,
        callbackUrl: this.callbackUrlValue,
        signal: this.abortController.signal
      });

      if (result.aborted) {
        // User canceled the authentication
        return;
      }

      // If not redirected, callbackRes likely contained a turbo-stream update already
    } catch (err) {
      console.error("Passkey authentication failed:", err);
      alert("Authentication failed. Please try again.");
    }
  }

  disconnect() {
    this.abortController?.abort();
  }
}
