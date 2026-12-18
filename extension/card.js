// The card that confirms a save. Design: "Save card" boards, page "Chrome extension", in the Paper
// file "Nen · Midnight". Everything is built with DOM calls and drawn on a canvas rather than written
// as HTML or loaded as an image, because many sites block those.
(() => {
  if (globalThis.nenCard) return;
  globalThis.nenCard = true;

  const VISIBLE_FOR = 5000;
  const FADE = 200;
  const MAX_SUGGESTIONS = 5;
  /** A note is saved this long after the last key, and again when the card closes. */
  const NOTE_PAUSE = 1000;
  /** Where "Get Nen" goes. The button stays hidden until there is a page to send people to. */
  const DOWNLOAD_URL = null;

  const ICONS = {
    tag: "m16.258 10l-.5 4H19.5c.543.036 1 .428 1 1s-.457.964-1 1h-3.992l-.516 4.124c-.102.535-.549.939-1.116.868s-.9-.572-.868-1.116L13.492 16H9.508l-.516 4.124c-.102.535-.549.939-1.116.868s-.9-.572-.868-1.116L7.492 16H4.5c-.198-.013-.325-.033-.5-.134a1 1 0 0 1-.466-.607c-.176-.656.327-1.217.966-1.259h3.242l.5-4H5c-.198-.013-.325-.033-.5-.134a1 1 0 0 1-.466-.607C3.858 8.603 4.361 8.042 5 8h3.492l.516-4.124c.102-.535.549-.939 1.116-.868s.9.572.868 1.116L10.508 8h3.984l.516-4.124c.102-.535.549-.939 1.116-.868s.9.572.868 1.116L16.508 8H20c.198.013.325.033.5.134c.228.132.398.353.466.607c.176.656-.327 1.217-.966 1.259Zm-6 0l-.5 4h3.984l.5-4Z",
    note: "M8.741 14.966c-.842-.226-.996-1.396-.241-1.832c.175-.101.302-.121.5-.134h3c.451.03.844.288.966.741c.176.656-.327 1.217-.966 1.259H9Zm0-5c-.978-.262-.978-1.67 0-1.932L9 8h6c.451.03.844.288.966.741c.176.656-.327 1.217-.966 1.259H9ZM20 20.057c-.063 1.1-.843 1.88-1.943 1.943H5.943c-.593-.034-1.131-.275-1.508-.745c-.282-.352-.409-.753-.435-1.198V3.943c.034-.593.275-1.131.745-1.508c.352-.282.753-.409 1.198-.435h12.114c1.1.063 1.88.843 1.943 1.943ZM6.006 4.006v15.988h11.988V4.006Z",
    close: "M10.586 12.001L4.929 6.344c-.359-.41-.404-1.01 0-1.414c.404-.405 1.005-.359 1.414 0L12 10.586l5.657-5.656c.409-.359 1.01-.404 1.414 0s.359 1.005 0 1.414l-5.657 5.657l5.657 5.656c.359.41.404 1.011 0 1.415s-1.005.359-1.414 0L12 13.415l-5.657 5.657c-.409.359-1.01.404-1.414 0s-.359-1.005 0-1.414Z",
  };

  const STYLE = `
    :host { all: initial !important; position: fixed !important; top: 16px !important; right: 16px !important; z-index: 2147483647 !important; }
    .stack { display: flex; flex-direction: column; gap: 8px; }
    * { box-sizing: border-box; margin: 0; font: 400 14px/20px Inter, system-ui, sans-serif; color: #161616; }
    .card { display: flex; flex-direction: column; gap: 12px; width: 320px; max-width: calc(100vw - 32px); padding: 12px; background: #fff;
      border-radius: 10px; box-shadow: 0 12px 32px rgb(18 35 60 / 0.18), 0 1px 3px rgb(18 35 60 / 0.12);
      transition: opacity ${FADE}ms, transform ${FADE}ms; color-scheme: light; }
    .card.hidden { opacity: 0; transform: translateY(-8px); }
    @media (prefers-reduced-motion: reduce) { .card { transition: opacity ${FADE}ms; } .card.hidden { transform: none; } }
    .row { display: flex; align-items: center; gap: 12px; }
    .message { justify-content: space-between; padding-left: 4px; min-height: 28px; }
    .words { display: flex; flex-direction: column; gap: 2px; flex: 1; min-width: 0; }
    .strong { font-weight: 500; }
    .title { color: #566377; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    canvas { width: 56px; height: 56px; flex-shrink: 0; border-radius: 6px; background: #f5f0e6; outline: 1px solid rgb(18 35 60 / 0.1); outline-offset: -1px; }
    button { all: unset; box-sizing: border-box; cursor: pointer; font: 500 14px/20px Inter, system-ui, sans-serif; color: #161616; }
    .button { display: flex; align-items: center; justify-content: center; gap: 6px; height: 28px; padding: 0 12px; flex-shrink: 0; border: 1px solid #dadada; border-radius: 6px; }
    .button:hover { background: #f5f0e6; }
    .primary { border-color: #12233c; background: #12233c; color: #f5f0e6; }
    .primary:hover { background: #12233c; opacity: 0.9; }
    button:focus-visible { outline: 2px solid #12233c; outline-offset: 2px; }
    .actions { display: flex; gap: 8px; }
    .actions .button { flex: 1; }
    svg { display: block; flex-shrink: 0; }
    .field { display: flex; flex-wrap: wrap; align-items: center; gap: 4px; padding: 3px; border: 1px solid #dadada; border-radius: 6px; cursor: text; }
    .field:focus-within, textarea:focus { border-color: #161616; }
    .chip { display: flex; align-items: center; gap: 6px; max-width: 100%; height: 28px; padding: 0 8px 0 12px; border-radius: 6px; background: #f5f0e6; }
    .chip span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
    input { all: unset; box-sizing: border-box; flex: 1; min-width: 80px; height: 28px; padding: 0 8px; font: 400 14px/20px Inter, system-ui, sans-serif; color: #161616; }
    textarea { all: unset; box-sizing: border-box; display: block; width: 100%; height: 84px; padding: 7px 11px; overflow-y: auto; white-space: pre-wrap; overflow-wrap: anywhere;
      border: 1px solid #dadada; border-radius: 6px; font: 400 14px/20px Inter, system-ui, sans-serif; color: #161616; }
    ::placeholder { color: #566377; }
    .suggestion { display: block; width: 100%; height: 32px; padding: 6px 12px; border-radius: 6px; font-weight: 400; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
    .suggestion:hover, .suggestion.on { background: #f5f0e6; }
    .end { display: flex; justify-content: flex-end; }
  `;

  // MARK: - Building blocks

  function el(tag, className, ...children) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    node.append(...children);
    return node;
  }

  function button(label, className, onClick, icon) {
    const node = el("button", className, ...(icon ? [drawIcon(icon, 14)] : []), label);
    node.type = "button";
    node.addEventListener("click", onClick);
    return node;
  }

  function drawIcon(name, size, colour = "#161616") {
    const ns = "http://www.w3.org/2000/svg";
    const svg = document.createElementNS(ns, "svg");
    for (const [key, value] of Object.entries({ width: size, height: size, viewBox: "0 0 24 24", "aria-hidden": "true" })) {
      svg.setAttribute(key, value);
    }
    const path = document.createElementNS(ns, "path");
    path.setAttribute("fill", colour);
    path.setAttribute("d", ICONS[name]);
    svg.append(path);
    return svg;
  }

  function drawThumbnail(dataURL) {
    const canvas = el("canvas");
    canvas.width = canvas.height = 168;
    if (!dataURL) return canvas;
    const bytes = Uint8Array.from(atob(dataURL.split(",")[1]), (letter) => letter.charCodeAt(0));
    createImageBitmap(new Blob([bytes], { type: "image/jpeg" })).then((image) => {
      // Fills the square, cropping what doesn't fit.
      const side = Math.min(image.width, image.height);
      canvas.getContext("2d").drawImage(image, (image.width - side) / 2, (image.height - side) / 2, side, side, 0, 0, 168, 168);
    }, () => {});
    return canvas;
  }

  function drawSwatch(hex) {
    const canvas = el("canvas");
    canvas.width = canvas.height = 168;
    const context = canvas.getContext("2d");
    context.fillStyle = hex;
    context.fillRect(0, 0, 168, 168);
    return canvas;
  }

  /** Never throws: a page outlives the extension when that is updated or removed. */
  const send = async (message) => {
    try {
      return await chrome.runtime.sendMessage(message);
    } catch {
      return { type: "failed" };
    }
  };

  // MARK: - The stack

  // One card for each save, newest at the bottom, so one never takes the place of another that is
  // still being typed in.
  const cards = new Map();
  /** While a screenshot is taken. */
  let isHidden = false;
  const host = document.createElement("div");
  const root = host.attachShadow({ mode: "closed" });
  const sheet = new CSSStyleSheet();
  sheet.replaceSync(STYLE);
  root.adoptedStyleSheets = [sheet];
  const stack = el("div", "stack");
  root.append(stack);
  // Typing here shouldn't set off the page's own shortcuts.
  for (const type of ["keydown", "keyup", "keypress", "paste", "copy", "cut"]) {
    host.addEventListener(type, (event) => event.stopPropagation());
  }
  addEventListener("pagehide", () => {
    for (const card of cards.values()) {
      card.saveNote();
      card.failed.forEach((change) => card.send(change));
    }
  });

  // MARK: - A card

  class Card {
    constructor(data) {
      this.id = data.id;
      this.sentNote = "";
      /** The last version Nen is known to hold, and those sent since. Nen leaves the note alone if it holds anything else, written in the app since. */
      this.sentNotes = [""];
      /** Changes shown in the card that Nen doesn't have yet: on their way, or failed. */
      this.unsaved = [];
      this.card = el("div", "card hidden");
      this.card.setAttribute("role", "status");
      this.card.addEventListener("keydown", (event) => {
        if (event.key === "Escape") this.close();
      });
      this.card.addEventListener("pointerenter", () => {
        this.isHovered = true;
        this.wait();
      });
      this.card.addEventListener("pointerleave", () => {
        this.isHovered = false;
        this.wait();
      });
      this.card.addEventListener("focusin", () => {
        this.isFocused = true;
        this.wait();
      });
      this.card.addEventListener("focusout", (event) => {
        if (event.relatedTarget && this.card.contains(event.relatedTarget)) return;
        this.isFocused = false;
        this.saveNote();
        this.wait();
      });

      cards.set(this.id, this);
      stack.append(this.card);
      if (!host.isConnected && !isHidden) document.documentElement.append(host);
      this.update(data);
      // Laid out once while hidden, so it fades in.
      this.card.getBoundingClientRect();
      this.card.classList.remove("hidden");
    }

    update(data) {
      this.data = data;
      this.tags = data.tags ?? [];
      this.render();
      this.watch();
      this.wait();
    }

    /** While saving, notices if the extension is stopped, which would leave the card waiting for ever. */
    watch() {
      const isSaving = this.data.state === "saving";
      if (!isSaving) {
        this.connection?.disconnect();
        this.connection = null;
      } else if (!this.connection) {
        try {
          this.connection = chrome.runtime.connect();
          this.connection.onDisconnect.addListener(() => this.update({ ...this.data, state: "failed" }));
        } catch {
          this.data.state = "failed";
          this.render();
        }
      }
    }

    /** Fades away after a while, but never under the pointer, while typing or before the save is done. */
    wait() {
      clearTimeout(this.timer);
      if (this.isHovered || this.isFocused || this.failed.length || this.data.state === "saving") return;
      this.timer = setTimeout(() => this.close({ isAutomatic: true }), VISIBLE_FOR);
    }

    get failed() {
      return this.unsaved.filter((change) => change.hasFailed);
    }

    /** Tries again what failed, and stays open if it still can't be saved. Closing it once more, with
     *  nothing changed since, gives that up. */
    close({ isAutomatic = false } = {}) {
      clearTimeout(this.timer);
      if (!isAutomatic) this.isLeaving = true;
      this.saveNote();
      this.closing ??= this.finish().finally(() => {
        this.closing = null;
        this.isLeaving = false;
      });
      return this.closing;
    }

    async finish() {
      this.failed.forEach((change) => this.send(change));
      while (this.unsaved.some((change) => !change.hasFailed)) await Promise.all(this.unsaved.map((change) => change.sending));
      if (this.failed.length && !this.wasAskedToClose) {
        this.wasAskedToClose = this.isLeaving;
        return;
      }
      // Someone came back to it while the last change was on its way.
      if (!this.isLeaving && (this.isHovered || this.isFocused)) return;
      this.card.classList.add("hidden");
      if (cards.get(this.id) === this) cards.delete(this.id);
      setTimeout(() => {
        this.card.remove();
        if (!cards.size) host.remove();
      }, FADE);
    }

    /** Makes one change in Nen. It takes the place of earlier ones to the same tag, or to the note, so
     *  those aren't tried again if they fail. */
    change(message) {
      const about = message.type === "note" ? "note" : `#${fold(message.tag)}`;
      this.unsaved = this.unsaved.filter((change) => !(change.hasFailed && change.about === about));
      this.unsaved.forEach((change) => (change.isReplaced ||= change.about === about));
      this.wasAskedToClose = false;
      const change = { message, about };
      this.unsaved.push(change);
      this.send(change);
    }

    send(change) {
      change.isRetry = change.hasFailed;
      change.hasFailed = false;
      change.sending = send({ ...change.message, id: this.data.itemID }).then((answer) => {
        change.hasFailed = answer?.type !== "edited";
        change.isOutdated = answer?.reason === "changed";
        // Nen now holds these words, so nothing older is expected there.
        if (!change.hasFailed && change.about === "note") this.sentNotes = this.sentNotes.slice(this.sentNotes.lastIndexOf(change.message.text));
        if (!change.hasFailed || change.isReplaced) this.unsaved = this.unsaved.filter((each) => each !== change);
        this.drawError();
        this.wait();
      });
      this.drawError();
    }

    drawError() {
      this.error?.remove();
      const { failed } = this;
      if (!failed.length) {
        if (!this.unsaved.some((change) => change.isRetry)) return;
        this.error = this.message("Saving");
        this.card.append(this.error);
        return;
      }
      const notes = failed.filter((change) => change.about === "note").length;
      const text = !notes ? "Couldn’t save the tags" : notes === failed.length ? "Couldn’t save the note" : "Couldn’t save your changes";
      // The page has outlived the extension, which can't be reached again from here.
      if (!chrome.runtime?.id) this.error = this.message(notes ? `${text}, copy it and reload the page` : text);
      else if (failed.every((change) => change.isOutdated)) this.error = this.message("The note was changed in Nen");
      else this.error = this.message(text, button("Try again", "button", () => failed.forEach((change) => this.send(change))));
      this.card.append(this.error);
    }

    render() {
      const { state } = this.data;
      if (state === "saved") {
        this.extra = el("div", "actions", button("Add tag", "button", () => this.editTags(), "tag"), button("Add note", "button", () => this.editNote(), "note"));
        this.card.replaceChildren(this.summary("Saved to Nen"), this.extra);
      } else if (state === "duplicate") {
        this.card.replaceChildren(this.summary("Already in Nen"));
      } else if (state === "batch") {
        const { saved, failed } = this.data;
        const text = !failed ? `Saved ${saved} to Nen` : saved ? `Saved ${saved}, couldn’t save ${failed}` : "Couldn’t save these images";
        this.card.replaceChildren(this.message(text));
      } else if (state === "saving") {
        this.card.replaceChildren(this.message("Saving to Nen"));
      } else {
        this.card.replaceChildren(this.failure());
      }
    }

    summary(text) {
      const words = el("div", "words", el("p", "strong", text));
      if (this.data.title) words.append(el("p", "title", this.data.title));
      // Quotes, and links Nen is still reading, have no picture yet.
      if (this.data.colour) return el("div", "row", drawSwatch(this.data.colour), words);
      if (!this.data.thumbnail) return el("div", "row message", words);
      return el("div", "row", drawThumbnail(this.data.thumbnail), words);
    }

    message(text, ...actions) {
      return el("div", "row message", el("p", "strong", text), ...actions);
    }

    failure() {
      const { reason, request } = this.data;
      const what = this.data.what ?? "image";
      if (reason === "missing") {
        const get = DOWNLOAD_URL && button("Get Nen", "button primary", () => open(DOWNLOAD_URL, "_blank", "noopener"));
        return this.message("Nen isn’t on this Mac", ...(get ? [get] : []));
      }
      if (reason === "unsupported") return this.message(`Nen can’t save this kind of ${what}`);
      if (reason === "tooLarge") return this.message(`This ${what} is over 100 MB`);
      if (reason === "noPicker") return this.message("Chrome only picks colours on https pages");
      if (reason === "moved") return this.message("The tab changed before the screenshot was done");
      if (reason === "invalid") return this.message(`Nen can’t save this ${what}`);
      const retry = button("Try again", "button", async () => {
        retry.disabled = true;
        // Only fails when the extension was updated or removed since the page was opened.
        const answer = await send({ type: "retry", request, id: this.id });
        if (answer?.type === "failed") this.card.replaceChildren(this.message("Reload the page to try again"));
        else this.close();
      });
      return this.message(`Couldn’t save this ${what}`, ...(request && !request.noRetry ? [retry] : []));
    }

    showExtra(...nodes) {
      const extra = el("div", "words", ...nodes);
      extra.style.gap = "12px";
      this.extra.replaceWith(extra);
      this.extra = extra;
    }

    // MARK: - Tags

    async editTags() {
      const input = el("input");
      input.placeholder = "Tag";
      input.setAttribute("aria-label", "Add tag");
      const field = el("div", "field", input);
      const list = el("div");
      let all = [];
      let highlighted = -1;

      const suggestions = () => suggest(input.value, all, this.tags);
      const drawList = () => {
        list.replaceChildren(
          ...suggestions().map((tag, index) => {
            const row = button(tag, index === highlighted ? "suggestion on" : "suggestion", () => add(tag));
            row.tabIndex = -1;
            // Keeps the cursor in the field.
            row.addEventListener("pointerdown", (event) => event.preventDefault());
            return row;
          }),
        );
        list.hidden = !list.childElementCount;
      };
      const draw = () => {
        const chips = this.tags.map((tag) => {
          const remove = button("", "", () => change("removeTag", tag));
          remove.setAttribute("aria-label", `Remove ${tag}`);
          remove.append(drawIcon("close", 12, "#566377"));
          return el("div", "chip", el("span", "", tag), remove);
        });
        // The field itself stays put, or it would lose the cursor.
        field.querySelectorAll(".chip").forEach((chip) => chip.remove());
        input.before(...chips);
        drawList();
      };
      const change = (type, tag) => {
        this.tags = this.tags.filter((each) => fold(each) !== fold(tag));
        if (type === "addTag") this.tags.push(tag);
        this.change({ type, tag });
        draw();
        input.focus();
      };
      const add = (text) => {
        input.value = "";
        highlighted = -1;
        const tag = text.replace(/^[\s#]+/, "").replace(/\s+/g, " ").trim();
        // In the library's own spelling, as Nen will save it.
        if (tag) change("addTag", all.find((each) => fold(each) === fold(tag)) ?? tag);
      };
      const addAll = (text) => text.split(",").forEach(add);

      field.addEventListener("click", () => input.focus());
      input.addEventListener("input", () => {
        highlighted = -1;
        // A comma ends a tag, as in the app.
        if (input.value.includes(",")) addAll(input.value);
        drawList();
      });
      input.addEventListener("keydown", (event) => {
        if (event.isComposing) return;
        const found = suggestions();
        if (event.key === "Enter") {
          event.preventDefault();
          if (found[highlighted]) add(found[highlighted]);
          else if (input.value.trim()) addAll(input.value);
          else this.close();
        } else if (event.key === "Backspace" && !input.value && this.tags.length) {
          change("removeTag", this.tags.at(-1));
        } else if (event.key === "ArrowDown" || event.key === "ArrowUp") {
          event.preventDefault();
          highlighted = Math.min(Math.max(highlighted + (event.key === "ArrowDown" ? 1 : -1), -1), found.length - 1);
          drawList();
        }
      });

      this.showExtra(field, list);
      draw();
      input.focus();
      all = (await send({ type: "tags" }))?.tags ?? [];
      drawList();
    }

    // MARK: - Note

    editNote() {
      const area = el("textarea");
      area.placeholder = "Note";
      area.setAttribute("aria-label", "Note");
      area.addEventListener("input", () => {
        this.draft = area.value;
        clearTimeout(this.pause);
        this.pause = setTimeout(() => this.saveNote(), NOTE_PAUSE);
      });
      area.addEventListener("keydown", (event) => {
        if (event.key === "Enter" && event.metaKey) this.close();
      });
      this.showExtra(area, el("div", "end", button("Done", "button primary", () => this.close())));
      area.focus();
    }

    /** Sends the note if it has changed since it was last sent. */
    saveNote() {
      clearTimeout(this.pause);
      if (this.draft === undefined || this.draft === this.sentNote) return;
      this.sentNote = this.draft;
      this.change({ type: "note", text: this.draft, known: [this.sentNotes[0], ...this.sentNotes.slice(1).slice(-50)] });
      this.sentNotes.push(this.draft);
    }
  }

  const fold = (word) => word.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLowerCase();

  /** The same order as in the app: tags that start with the words, then ones that contain them. */
  function suggest(text, all, used) {
    const query = fold(text.trim().replace(/^#+/, "").trim());
    const taken = new Set(used.map(fold));
    const free = all.filter((tag) => !taken.has(fold(tag)));
    const starting = free.filter((tag) => fold(tag).startsWith(query));
    const containing = free.filter((tag) => !fold(tag).startsWith(query) && fold(tag).includes(query));
    return [...starting, ...containing].slice(0, MAX_SUGGESTIONS);
  }

  chrome.runtime.onMessage.addListener((message, _, respond) => {
    // Kept out of screenshots.
    if (message.type === "hideCards") {
      isHidden = message.hidden;
      if (isHidden) host.remove();
      else if (cards.size) document.documentElement.append(host);
      respond(true);
      return;
    }
    if (message.type !== "card") return;
    const card = cards.get(message.card.id);
    if (card) card.update(message.card);
    else new Card(message.card);
  });
})();
