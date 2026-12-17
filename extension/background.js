import { ask } from "./nen.js";
import { loadImage } from "./image.js";

const MENU_ID = "save-to-nen";
/** Saves quicker than this go straight to "Saved", without flashing "Saving" first. */
const SAVING_DELAY = 600;
const EDIT_TIMEOUT = 15_000;

chrome.runtime.onInstalled.addListener(() => {
  chrome.contextMenus.removeAll(() => {
    chrome.contextMenus.create({ id: MENU_ID, title: "Save to Nen", contexts: ["image"] });
  });
});

chrome.contextMenus.onClicked.addListener((info, tab) => {
  if (info.menuItemId !== MENU_ID || !info.srcUrl || tab?.id === undefined) return;
  void save(tab.id, {
    imageURL: info.srcUrl,
    frameId: info.frameId ?? 0,
    pageURL: info.pageUrl ?? tab.url ?? "",
    pageTitle: tab.title ?? "",
  });
});

async function save(tabId, request, id = crypto.randomUUID()) {
  const slow = setTimeout(() => show(tabId, { id, state: "saving", request }), SAVING_DELAY);
  const awake = stayAwake();
  let card;
  try {
    const { blob, title } = await loadImage(tabId, request);
    const { type, ...reply } = await ask({ type: "save", title: title || request.pageTitle, pageURL: request.pageURL }, blob);
    card = { ...reply, itemID: reply.id, state: type };
  } catch (error) {
    console.warn("Nen could not save", error);
    card = { state: "failed", reason: error.reason };
  }
  clearTimeout(slow);
  clearInterval(awake);
  await show(tabId, { ...card, id, request });
}

/** Chrome stops an extension that has done nothing for 30 seconds, even in the middle of a download. */
function stayAwake() {
  return setInterval(() => chrome.runtime.getPlatformInfo(), 20_000);
}

// A card that is waiting keeps a connection open. If Chrome stops the extension it breaks, and the
// card says the save failed instead of waiting for ever.
chrome.runtime.onConnect.addListener(() => {});

/** The card is added only when there is something to show, so Nen runs on no page until it is used. */
async function show(tabId, card) {
  try {
    await chrome.scripting.executeScript({ target: { tabId }, files: ["card.js"] });
    await chrome.tabs.sendMessage(tabId, { type: "card", card }, { frameId: 0 });
  } catch (error) {
    // The page was closed, or is one Chrome keeps extensions out of.
    console.warn("Nen could not show its card", error);
  }
}

// From the card. Only these messages reach Nen, whatever else is sent.
const EDITS = new Set(["tags", "addTag", "removeTag", "note"]);

/** One at a time for each item, so each starts from what the one before left. Kept here rather than in
 *  the card, so edits still waiting are made even when the page is closed. */
const edits = new Map();

function edit(message) {
  const deadline = Date.now() + EDIT_TIMEOUT;
  const answer = (edits.get(message.id) ?? Promise.resolve()).then(() => ask({ ...message, deadline }, undefined, deadline - Date.now()));
  const settled = answer.then(() => {}, () => {}).then(() => {
    if (edits.get(message.id) === settled) edits.delete(message.id);
  });
  edits.set(message.id, settled);
  return answer;
}

chrome.runtime.onMessage.addListener((message, sender, respond) => {
  if (message.type === "retry" && sender.tab?.id !== undefined) {
    void save(sender.tab.id, message.request, message.id);
    return false;
  }
  if (!EDITS.has(message.type)) return false;
  const answer = message.type === "tags" ? ask(message) : edit(message);
  answer.then(respond, (error) => respond({ type: "failed", reason: error.reason }));
  return true; // Answers later.
});
