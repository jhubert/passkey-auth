import * as WebAuthnJSON from "@github/webauthn-json";
import { post } from "@rails/request.js";

export async function register({ challengeUrl, callbackUrl, signal, nickname, userName } = {}) {
  // 1) Ask server for PublicKey options
  const credentialRes = await post(challengeUrl, {
    body: { name: userName },
    contentType: "application/json",
    responseKind: "json",
    signal
  });
  if (!credentialRes.ok) throw new Error(`Register options HTTP ${credentialRes.status}`);

  const publicKey = await credentialRes.json;

  // 2) Perform WebAuthn assertion (user presence / verification)
  let credential;
  try {
    credential = await WebAuthnJSON.create({ publicKey });
  } catch (e) {
    if (e?.name === "NotAllowedError" || e?.name === "AbortError") {
      // benign: user canceled / dismissed prompt
      return { aborted: true };
    }
    throw e;
  }

  if (!nickname) {
    nickname = await generatePasskeyName(credential);
  }

  // 3) Send credential to server (Turbo Stream capable)
  const callbackRes = await post(callbackUrl, {
    body: JSON.stringify({ nickname, credential }),
    contentType: "application/json",
    responseKind: "turbo-stream",
    signal
  });

  return { aborted: false, response: callbackRes };
}

export async function authenticate({ authUrl, callbackUrl, signal } = {}) {
  // 1) Ask server for PublicKey options
  const authRes = await post(authUrl, {
    contentType: "application/json",
    responseKind: "json",
    signal
  });
  if (!authRes.ok) throw new Error(`Auth options HTTP ${authRes.status}`);

  const publicKey = await authRes.json;

  // 2) Perform WebAuthn assertion (user presence / verification)
  let credential;
  try {
    credential = await WebAuthnJSON.get({ publicKey });
  } catch (e) {
    if (e?.name === "NotAllowedError" || e?.name === "AbortError") {
      // benign: user canceled / dismissed prompt
      return { aborted: true };
    }
    throw e;
  }

  // 3) Send credential to server (Turbo Stream capable)
  const callbackRes = await post(callbackUrl, {
    body: JSON.stringify({ credential }),
    contentType: "application/json",
    responseKind: "turbo-stream",
    signal
  });

  if (callbackRes.redirected) {
    window.Turbo.visit(callbackRes.response.url);
  }

  return { aborted: false, response: callbackRes };
}

async function generatePasskeyName(credential) {
  const attachment = credential.authenticatorAttachment; // 'platform' or 'cross-platform'
  const ua = navigator.userAgent.toLowerCase();
  let name = '';

  if (attachment === 'platform') {
    if (ua.includes('windows')) {
      name = 'Windows Hello';
    } else if (ua.includes('macintosh') || ua.includes('mac os x')) {
      name = 'Mac Touch ID';
    } else if (ua.includes('iphone') || ua.includes('ipad')) {
      name = ua.includes('iphone') ? 'iPhone Touch ID' : 'iPad Touch ID';
    } else if (ua.includes('android')) {
      name = 'Android Biometric';
    } else {
      name = 'Platform Authenticator';
    }
  } else {
    name = 'External Security Key'; // e.g., YubiKey or 1Password
  }

  return name;
}
