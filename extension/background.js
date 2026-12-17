import { ask } from "./nen.js";
import { loadImage } from "./image.js";

const MENU_ID = "save-to-nen";
/** Saves quicker than this go straight to "Saved", without flashing "Saving" first. */
const SAVING_DELAY = 600;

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

async function save(tabId, request) {
  const slow = setTimeout(() => show(tabId, { state: "saving" }), SAVING_DELAY);
  let card;
  try {
    const { blob, title } = await loadImage(tabId, request);
    const { type, ...reply } = await ask({ type: "save", title: title || request.pageTitle, pageURL: request.pageURL }, blob);
    card = { ...reply, state: type };
  } catch (error) {
    console.warn("Nen could not save", error);
    card = { state: "failed", reason: error.reason };
  }
  clearTimeout(slow);
  await show(tabId, { ...card, request });
}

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

chrome.runtime.onMessage.addListener((message, sender, respond) => {
  if (message.type === "retry" && sender.tab?.id !== undefined) {
    void save(sender.tab.id, message.request);
    return false;
  }
  if (!EDITS.has(message.type)) return false;
  ask(message).then(respond, (error) => respond({ type: "failed", reason: error.reason }));
  return true; // Answers later.
});
