# Competing with Resurf

Researched 2026-12-14. Sources at the end.

## What Resurf is

Resurf calls itself "A Personal Context Library": a local-first Mac app for saving anything into one searchable library, which you can then hand to AI agents. One designer, Deep Lakhani, builds and supports it.

**Timeline**
- **Jan 2026:** beta.
- **Sep 13, 2026:** Product Hunt launch, #1 of the day.
- **Nov 22, 2026:** relaunched on Product Hunt as a "Personal Knowledge Base & Bookmark Manager", #3 of the day.
- **Nov 5, 2026:** latest version found, v2.15.0.

**Price.** No subscription on either licence. Both cover 2 Macs, with a 7-day trial and a 14-day refund. The iPhone and iPad app is free.

| Licence | Launch price (usual) | Updates |
|---|---|---|
| Standard | $39 ($49) | 2 years, then $29 for 2 more |
| Lifetime | $79 ($99) | All future updates |

**Features**
- **Capture:** a global shortcut, Spotlight-style search, macOS Services, drag and drop, a Chrome extension, the iPhone and iPad share sheet, and voice memos.
- **Content types:** articles, images, video, YouTube, tweets, GitHub, PDFs, audio, code and Markdown notes. It has a reader with highlights, plus PDF annotation.
- **Organising:** an Inbox ("save now, sort later", one key to sort an item), Spaces, tags, Smart Spaces, colour filters and note properties.
- **Search:** full-text search across notes, articles, PDFs and text inside screenshots, plus semantic search ("by meaning") and a "Similar Vibe" feature.
- **AI (opt-in, bring your own key):** works with OpenAI, Anthropic, Gemini, OpenRouter or local Ollama.
  - **"Organizes itself":** new saves get a title, tags and a Space automatically.
  - **Summaries:** for images, articles and PDFs.
  - **Assistant:** answers questions about your library.
- **Agents:** MCP (`resurf_find`, `resurf_read`) for Claude, Cursor and Codex, plus a CLI.
- **Storage:** stays on your devices, with optional private iCloud sync. No account needed.
- **Platforms:** macOS 14.3+, native Swift. The iPhone and iPad apps are companions. No Windows or web.
- **Look:** white page, light serif headlines and black pill buttons. People compare it favourably to mymind.

**Weaknesses found** (there are few public reviews so far)
- No bulk import from Raindrop. A user said they'd switch if it existed.
- Onboarding doesn't make clear what syncs through iCloud and what stays local.
- Price pushback from hobbyists, who suggested about €10 instead of $29–49.
- One early report that the Intel build didn't work (January, possibly fixed).
- Built and supported by one person, which is a risk for buyers. Kura has the same issue, so it isn't an angle to sell on.
- It's growing in every direction: reader, PDF annotation, voice memos, AI assistant, knowledge base, bookmark manager. The relaunch name shows it moving toward DEVONthink, mymind and Raindrop.

## The hard truth

**Resurf already ships nearly every feature Kura has planned**, including the ones that looked like Kura's edges in the Eagle report:

| Kura plan | Resurf |
|---|---|
| Menu bar capture shortcut | ✅ |
| Inbox, then sort | ✅ |
| Spaces and tags | ✅ (and Smart Spaces) |
| Text search in screenshots | ✅ |
| AI that sorts the Inbox | ✅ "Organizes itself" |
| Bring your own key, any provider, Ollama | ✅ |
| MCP for agents | ✅ plus a CLI |
| iPhone capture | ✅ free app |
| iCloud sync, local-first, no account | ✅ |
| One-time price | ✅ $39 |

A Kura that matches this list launches a year behind a well-reviewed, actively shipped competitor. **Kura needs a different core idea, not a different coat of paint.**

## Where Kura can win

Resurf is turning into a library for knowledge workers: things to read, recall and feed to AI. Eagle is a library for professional asset managers. The space between them is open: **somewhere to keep what inspires you and come back to it.** Pick one or two of these and build Kura around them.

1. **Visual first, for taste rather than knowledge.**
   - Resurf's centre is articles, PDFs, notes and reading. Kura's centre would be images, screenshots, colours, type and quotes.
   - The library looks like a gallery or mood board, not a list.
   - This fits the "Gallery dark" design direction, and Resurf's plain white look is the opposite.
2. **Bring things back to you** (the "kura" storehouse idea: treasures you take out again).
   - Most libraries are save-and-forget.
   - Kura could show you old saves every day, put together "you saved these three months ago" sets, or offer a random walk through the library. A calm, deliberate ritual.
   - Resurf is about search and asking. Kura can be about seeing your things again.
   - Check whether Resurf's "Similar Vibe" heads this way.
3. **Boards you make and share.**
   - Turn a Space into an arranged board or canvas and export it as an image, PDF or private link to send to a client or friend.
   - Neither Resurf nor Eagle shares anything; both stay local.
   - This is the biggest gap, but it needs a server for links. An image or PDF export avoids that.
4. **Switching tools.**
   - Import from Raindrop (an unmet Resurf request), Eagle libraries, Pinterest boards, mymind and Are.na.
   - Every import is a direct pitch to someone else's users.
5. **Price for the hobbyist.**
   - Resurf costs $39 for 2 years of updates or $79 for life, and hobbyists push back on that.
   - Kura at $19–25 one-time, or a free tier with a size cap, takes the price-sensitive buyers.
6. **Sync you can see.** Show clearly what syncs and what's local, which is a direct fix for a Resurf complaint. It's small, but it's the kind of polish that wins comparison posts.

## Where not to compete with Resurf

- A reader or highlighter for articles
- PDF annotation
- Voice memos and audio transcription
- Leading with the AI assistant or MCP
- Notes and knowledge-base features

Resurf is ahead on all of these and is investing in them. Keep MCP and bring-your-own-key AI as quiet extras.

## Suggested positioning

| | For | Promise |
|---|---|---|
| **Eagle** | Professionals with big asset libraries | Organise every file |
| **Resurf** | Knowledge workers and their AI agents | Remember and recall everything |
| **Kura** | People who collect taste | Keep what moves you, and see it again |

## Sources

- https://resurf.so
- https://resurf.so/faq
- https://resurf.so/license
- https://www.producthunt.com/posts/resurf-3
- https://www.producthunt.com/products/resurf-2?launch=resurf-3
- https://thesweetbits.com/tools/resurf-review/
- https://www.alternativeto.net/software/resurf/about/
- https://www.ifun.de/resurf-fuer-macos-sammelt-und-verwaltet-digitale-inhalte-272878/
- https://completeaitraining.com/ai-tools/resurf/
- https://www.everydev.ai/developers/resurf (v2.15.0 release)
