import { ask } from "./nen.js";
import { canSave, prepare } from "./page.js";

const MENU_ID = "save-to-nen";
/** Saves quicker than this go straight to "Saved", without flashing "Saving" first. */
const SAVING_DELAY = 600;
const EDIT_TIMEOUT = 15_000;
/** How long the toolbar button shows how a save went, on pages the card can't be shown on. */
const BADGE_FOR = 4000;

chrome.runtime.onInstalled.addListener(() => {
  chrome.contextMenus.removeAll(() => {
    chrome.contextMenus.create({
      id: MENU_ID,
      title: "Save to Nen",
      contexts: ["page", "frame", "selection", "link", "image", "video"],
    });
  });
});

chrome.contextMenus.onClicked.addListener((info, tab) => {
  if (info.menuItemId !== MENU_ID || tab?.id === undefined) return;
  const request = { frameId: info.frameId ?? 0, pageURL: info.pageUrl ?? tab.url ?? "", pageTitle: tab.title ?? "" };
  const selection = info.selectionText?.trim() ?? "";
  if (info.mediaType === "image" && info.srcUrl) {
    Object.assign(request, { what: "image", url: info.srcUrl });
  } else if (info.mediaType === "video") {
    Object.assign(request, { what: "video", url: info.srcUrl ?? "" });
  } else if (selection && (!info.linkUrl || /\s/.test(selection))) {
    // A single selected word on a link was most likely selected by the click itself.
    Object.assign(request, { what: "quote", selectionText: selection });
  } else if (info.linkUrl) {
    Object.assign(request, { what: "link", url: info.linkUrl });
  } else {
    Object.assign(request, { what: "page", pageURL: tab.url ?? request.pageURL, frameId: 0 });
  }
  void save(tab.id, request);
});

// The toolbar button, and its shortcut.
chrome.action.onClicked.addListener((tab) => {
  if (tab.id === undefined) return;
  if (!canSave(tab.url)) {
    void badge(tab.id, "failed", "Nen can’t save this page");
    return;
  }
  void save(tab.id, { what: "page", pageURL: tab.url, pageTitle: tab.title ?? "", frameId: 0, useSelection: true });
});

async function save(tabId, request, id = crypto.randomUUID()) {
  const slow = setTimeout(() => show(tabId, { id, state: "saving", request, what: request.what }), SAVING_DELAY);
  const awake = stayAwake();
  let card;
  let what = request.what;
  let files = [];
  try {
    const prepared = await prepare(tabId, request);
    what = prepared.what;
    files = prepared.files;
    const { type, ...reply } = await ask(prepared.message, files);
    card = { ...reply, itemID: reply.id, state: type };
  } catch (error) {
    console.warn("Nen could not save", error);
    card = { state: "failed", reason: error.reason };
  } finally {
    for (const file of files) await file.finish?.();
  }
  clearTimeout(slow);
  clearInterval(awake);
  await show(tabId, { ...card, id, request, what });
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
  } catch {
    // A page Chrome keeps extensions out of, such as a PDF, or one that was closed.
    if (card.state !== "saving") await badge(tabId, card.state, null);
  }
}

const BADGES = {
  saved: ["✓", "Saved to Nen"],
  duplicate: ["✓", "Already in Nen"],
  failed: ["!", "Couldn’t save this page"],
};

async function badge(tabId, state, title) {
  const [text, words] = BADGES[state] ?? BADGES.failed;
  try {
    await chrome.action.setBadgeBackgroundColor({ tabId, color: "#12233c" });
    await chrome.action.setBadgeTextColor?.({ tabId, color: "#f5f0e6" });
    await chrome.action.setBadgeText({ tabId, text });
    await chrome.action.setTitle({ tabId, title: title ?? words });
    setTimeout(() => {
      chrome.action.setBadgeText({ tabId, text: "" }).catch(() => {});
      chrome.action.setTitle({ tabId, title: "Save to Nen" }).catch(() => {});
    }, BADGE_FOR);
  } catch {
    // The tab was closed.
  }
}

// From the card. Only these messages reach Nen, whatever else is sent.
const EDITS = new Set(["tags", "addTag", "removeTag", "note"]);

/** One at a time for each item, so each starts from what the one before left. Kept here rather than in
 *  the card, so edits still waiting are made even when the page is closed. */
const edits = new Map();

function edit(message) {
  const answer = (edits.get(message.id) ?? Promise.resolve()).then(() => ask({ ...message, deadline: Date.now() + EDIT_TIMEOUT }, undefined, EDIT_TIMEOUT));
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
