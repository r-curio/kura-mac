# Kura as a better mymind

Researched 2026-12-14. Sources at the end.

## What mymind is

- **Philosophy.** "Remember everything. Organize nothing." It has no folders, no manual tagging, no social features, no collaboration and no ads, and it's private by default. A single card can be sent by expiring link, but there are no shared spaces.
- **Capture:**
  - Browser extensions (Chrome, Edge, Safari)
  - The iPhone and Android share sheet
  - Highlight-and-save text clippings
  - Siri and Shortcuts
  - MCP for Claude, ChatGPT and Raycast
- **Finding things:**
  - AI auto-tags everything
  - Search by colour, keyword, type and text inside images
  - Smart Spaces that fill themselves from a search
  - "Serendipity" brings back old cards, and opens after 20 cards
- **Reading.** A reading mode with highlights, article backup, AI summaries and "Same Vibe" similar-image search. These are all on the top tier only.
- **Platforms.** iPhone, iPad, Mac, Vision Pro, Android, web and extensions. Since v4.0 (Sep 2025) the apps are native and "your whole library is stored on the device", with sync. The Mac app needs macOS 15+ on an M1 or later.
- **Team.** A small independent team with no outside funding. 4.0 stars from about 420 App Store ratings.

| Plan | Price | Limits |
|---|---|---|
| Guest | Free | 100 cards |
| Bookmarker | $4.99/mo | No AI |
| Student of Life | $7.99/mo or $79/yr | AI tags, OCR, Smart Spaces, Serendipity |
| Mastermind | $12.99/mo or $129/yr | Adds reading mode, summaries, Same Vibe |

## What users complain about

1. **Price, by far.** Reviews say "Good design, crazy expensive!" and "the price is way too high for what it is". A toolfinder reviewer called it an expensive "fancy private Pinterest".
2. **Hard to move in or out.** There's no bulk import; one reviewer said they couldn't leave years of material elsewhere. Export only works from desktop Chrome or Edge.
3. **No sharing at all.** No shared Spaces and no family sharing. The no-sharing part is deliberate.
4. **Search misses things.** A user couldn't find a book they had saved.
5. **Bugs.** Note edits not saving, iPad layout glitches, and a slow sync after a major update.
6. **Features locked behind tiers.** The reading mode and Same Vibe sit on the $129/yr plan.

## Why mymind needs a subscription, and why Kura doesn't

mymind charges every month mostly because its **AI runs on its servers** (Bedrock, Cloudflare, Google). Kura can run all of that on the Mac itself:

| mymind feature | On-device equivalent | Cost to you |
|---|---|---|
| AI auto-tags and titles | Apple's on-device Foundation Models (macOS 26+) and Vision image classification | $0 |
| Text inside images | Vision OCR | $0 |
| Colour search | Pull a colour palette from each image locally | $0 |
| Same Vibe and search by meaning | On-device image and text embeddings (Core ML), stored in a local index | $0 |
| Summaries | Apple Foundation Models, or the user's own key or Ollama for better quality | $0 |

**No server means no running cost, which means Kura can be pay-once and still include the AI.** That's the strongest "better mymind" claim: **the same calm, AI-sorted library, with no subscription and no key to set up.**

This changes the earlier bring-your-own-key decision. **AI on the device becomes the default**, so it works the moment you install. Bring your own key is an optional upgrade for people who want stronger models.

## What a better mymind looks like

**Keep what makes mymind good:** no folders, no manual filing, AI sorting, a calm visual grid, privacy, and bringing old saves back.

**Fix what users complain about:**

1. **Pay once.** For example $39 with 2 years of updates and a $19 renewal, or $79 lifetime. A free tier could allow about 100 items. The pitch: "a year of mymind costs more than Kura forever".
2. **All features, no tiers.** Reading mode, Same Vibe and summaries come with every licence.
3. **Easy to move in, easy to leave.**
   - Importers for mymind's export, Pinterest boards, Raindrop, Pocket/Instapaper exports and Are.na.
   - Plain files on disk.
   - "Bring your mymind library over" is a direct pitch to people who already pay for mymind.
4. **Search that finds things.** Combine keyword, meaning, colour and text-in-image search into one search box, all local and instant.
5. **Mac-first capture.** A menu bar shortcut, a screenshot region straight into the library, and selected text from any app saved as a quote card. mymind's Mac capture leans on its browser extension.
6. **Calm sharing that's optional.** Export a Space as an image, PDF or static page. Nothing social and no feed, so it still fits the privacy-first idea while answering the "no sharing" complaint.
7. **Bringing old saves back, done properly.** A daily resurfacing moment that's part of the app, not unlocked after 20 cards.
8. **A distinct look.** Kura's Japanese-minimal style, not a copy of mymind's look. Being "a better mymind" is the pitch, not the visual style.

## Watch out for

- **Resurf already pitches itself as a pay-once mymind.** Its testimonials compare it favourably to mymind, it costs $39 and it runs locally, but its AI needs your own key or Ollama. Kura's edges over Resurf would be:
  - **AI that works out of the box**, with no key to set up
  - **Importing from mymind**
  - A **visual-first, mymind-like feel**, where Resurf feels more like a knowledge base
- **mymind is no longer cloud-only.** Its v4 stores the library on the device, so "local" alone won't win anyone over. Price, open data and no tiers will.
- **The on-device route needs a recent Mac and macOS.** Apple's Foundation Models need macOS 26+ and Apple Silicon. That's acceptable, since mymind's Mac app already needs macOS 15 on an M1 or later.
- **The council's warning still applies.** Taste collectors don't pay much, so test with paid pre-orders first. The best test audience is now mymind's paying users: ask them "would you switch for a one-time price?"

## Sources

- https://mymind.com
- https://mymind.com/pricing
- https://mymind.com/manifesto
- https://apps.apple.com/us/app/mymind-extend-your-mind/id1520332347
- https://academy.techpresso.co/reviews/is-mymind-worth-it
- https://www.saner.ai/blogs/mymind-reviews (written by a competitor)
- https://toolfinder.co/tools/mymind/reviews
- https://kimola.com/reports/unlock-mymind-app-insights-exclusive-feedback-report-app-store-us-154079
- https://alternativeto.net/software/mymind
- https://resurf.so
