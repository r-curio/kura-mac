const HOST = "com.rcurio.nen";
/** A multiple of three, so every piece is whole base64. Chrome allows 64 MB in one message. */
const PIECE = 3 * 256 * 1024;

export class SaveError extends Error {
  constructor(reason, detail) {
    super(detail ?? reason);
    this.reason = reason;
  }
}

/** Sends one request to Nen, with a file after it if there is one, and waits for the answer. */
export async function ask(message, file, timeout) {
  const port = chrome.runtime.connectNative(HOST);
  const answer = new Promise((resolve, reject) => {
    port.onMessage.addListener(resolve);
    port.onDisconnect.addListener(() => {
      const detail = chrome.runtime.lastError?.message ?? "";
      // Not connected, or the app has been deleted since it was.
      const isMissing = /not found|failed to start/i.test(detail);
      reject(new SaveError(isMissing ? "missing" : "library", detail));
    });
  });
  // Nen can go away while a file is still being read, before anything below waits for the answer.
  answer.catch(() => {});
  try {
    port.postMessage(message);
    if (file) {
      for (let start = 0; start < file.size; start += PIECE) {
        const bytes = new Uint8Array(await file.slice(start, start + PIECE).arrayBuffer());
        port.postMessage({ type: "data", base64: base64(bytes) });
      }
      port.postMessage({ type: "end" });
    }
  } catch {
    // The port closed; `answer` says why.
  }
  const late = timeout !== undefined && new Promise((_, reject) => setTimeout(() => reject(new SaveError("library", "No answer")), timeout));
  let reply;
  try {
    reply = await (late ? Promise.race([answer, late]) : answer);
  } finally {
    port.disconnect();
  }
  if (reply.type === "failed") throw new SaveError(reply.reason);
  return reply;
}

function base64(bytes) {
  let text = "";
  for (let i = 0; i < bytes.length; i += 0x8000) {
    text += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(text);
}
