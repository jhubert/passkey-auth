import { Controller } from "@hotwired/stimulus";
import * as WebAuthnJSON from "@github/webauthn-json";
import { post } from "@rails/request.js";

export default class extends Controller {
  static targets = ["signinButton"];
  static values = {
    challengePath: String,
    authenticationPath: String
  };

  connect() {
    if (!("PublicKeyCredential" in window)) {
      this.hidePasskeyButton();
      console.error("Passkeys not supported in this browser");
      return;
    }

    // Prefetch challenge early to preserve user gesture later
    this.challengePromise = this.fetchChallenge();

    this.abortController = null;
    this.busy = false;
  }

  disconnect() {
    // Ensure we cancel any pending ceremony when navigating away
    this.abortActiveCeremony();
  }

  async fetchChallenge() {
    try {
      const resp = await post(this.challengePathValue);
      if (!resp.ok) throw new Error("Challenge endpoint failed");
      return await resp.json;
    } catch (e) {
      console.error("Failed to fetch challenge:", e);
      return null; // degrade gracefully; button can fallback or show error
    }
  }

  hidePasskeyButton() {
    this.element.style.display = "none";
  }

  enableButton() {
    if (this.hasSigninButtonTarget) {
      this.signinButtonTarget.disabled = false;
    }
  }

  disableButton() {
    if (this.hasSigninButtonTarget) {
      this.signinButtonTarget.disabled = true;
    }
  }

  async signIn(event) {
    event.preventDefault();
    await this.initiateSignIn("required");
  }

  abortActiveCeremony() {
    if (this.abortController) {
      try { this.abortController.abort(); } catch {}
      this.abortController = null;
    }
    this.busy = false;
    this.enableButton();
  }

  async initiateSignIn(mediation = "required") {
    if (!("PublicKeyCredential" in window)) return;
    if (this.busy) return;

    // If a conditional ceremony might be running, cancel it before starting a required one
    this.abortActiveCeremony();

    this.busy = true;
    this.abortController = new AbortController();
    this.disableButton();

    const { signal } = this.abortController;

    try {
      // Use the pre-fetched challenge if available; else fetch now
      const publicKey = (await this.challengePromise) || (await this.fetchChallenge());
      if (!publicKey) throw new Error("No challenge options available");

      // Only pass 'mediation' if we're actually using conditional
      const opts = { publicKey, signal };
      if (mediation === "conditional") opts.mediation = "conditional";

      // IMPORTANT: call immediately (no more awaits before this point)
      const credential = await WebAuthnJSON.get(opts);

      if (credential) {
        await this.submitCredentialForVerification(credential);
      }
    } catch (error) {
      console.error("Passkey authentication error:", error);
      // Common fast-fails you might want to ignore quietly for conditional UI
      if (error.name === "AbortError") {
        // expected if we navigated or started another ceremony
      } else if (error.name === "NotAllowedError" && mediation === "conditional") {
        // user dismissed sheet; fine to ignore
      } else if (error.name === "SecurityError") {
        this.showErrorMessage("Passkey authentication isn't allowed in this context. Try another sign-in method.");
      } else if (error.name === "InvalidStateError") {
        this.showErrorMessage("This passkey is in an invalid state. Try another method or re-enroll.");
      } else {
        this.showErrorMessage("Passkey sign-in failed. Please try another method.");
      }
    } finally {
      this.busy = false;
      this.abortController = null;
      // Refresh the challenge for the *next* attempt to avoid replay issues
      this.challengePromise = this.fetchChallenge();
      this.enableButton();
    }
  }

  async submitCredentialForVerification(credential) {
    try {
      const response = await post(this.authenticationPathValue, { body: { credential } });
      const result = await response.json;

      if (response.ok && result.success) {
        window.Turbo.visit(result.redirect_url);
      } else {
        this.showErrorMessage(result.error || "Authentication failed");

        // Signal to browser that this credential wasn't recognized
        if (PublicKeyCredential.signalUnknownCredential) {
          PublicKeyCredential.signalUnknownCredential({
            rpId: window.location.hostname,
            credentialId: credential.id
          });
        }
      }
    } catch (error) {
      console.error("Credential verification error:", error);
      this.showErrorMessage("Please try signing in another way.");
    }
  }

  showErrorMessage(message) {
    let friendly = message;
    if (message && message.includes("credential not found")) {
      friendly = "This passkey isn't registered with your account. Sign in another way, then add this passkey in Security settings.";
    }

    // Display alert - customize this based on your app's alert system
    alert(friendly);
  }
}
