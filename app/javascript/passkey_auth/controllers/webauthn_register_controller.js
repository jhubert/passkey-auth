import { Controller } from "@hotwired/stimulus";
import { register } from "../lib/passkey";

export default class extends Controller {
  static targets = ["nickname"];
  static values = {
    callbackUrl: String,
    challengeUrl: String,
    nameSourceSelector: String
  };

  connect() {
    this.abortController = null;
  }

  async submit(event) {
    event.preventDefault();

    this.element.classList.add('opacity-50');
    const submitButton = this.element.querySelector('[type="submit"]');
    submitButton?.setAttribute('disabled', 'disabled');

    // Cancel any in-flight attempt
    this.abortController?.abort();
    this.abortController = new AbortController();

    const challengeUrl = this.challengeUrlValue || this.element.action;
    let userName = null;

    if (this.nameSourceSelectorValue) {
      const nameSource = document.querySelector(this.nameSourceSelectorValue);
      if (nameSource) {
        userName = nameSource.value;
      }
    }

    try {
      const response = await register({
        challengeUrl: challengeUrl,
        callbackUrl: this.callbackUrlValue,
        signal: this.abortController.signal,
        nickname: this.hasNicknameTarget ? this.nicknameTarget.value : null,
        userName: userName
      });

      if (response.aborted) {
        console.warn("Passkey registration request was aborted");
        return;
      }
    } catch (error) {
      if (error.name == "InvalidStateError") {
        alert("This security key is already registered to your account");
      } else if (error.name == "NotSupportedError") {
        alert("Your browser doesn't support security keys. Please try a modern browser.");
      } else if (error.message) {
        alert(`Registration failed: ${error.message}`);
      }
      console.error("Passkey error:", error);
      return;
    } finally {
      this.abortController = null;
      this.element.classList.remove('opacity-50');
      submitButton?.removeAttribute('disabled');
    }
  }

  disconnect() {
    this.abortController?.abort();
  }
}
