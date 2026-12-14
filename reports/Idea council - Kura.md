# Idea council: Kura (visual-first, with reading as a way in)

Run 2026-12-14. Five research seats ran in parallel, then a devil's advocate reviewed their findings, then I wrote the verdict.

**Verdict: Pivot.** The hybrid idea lands Kura second in a small market, behind Resurf, which already ships almost all of it. The built-in reader is the costliest and least wanted part. Pivot to a visual-only v1: capture images and quotes from any app, show them in a calm gallery, and make shareable Space exports the way new users find Kura. Before writing much code, run a paid pre-order test.

## Scorecard

| Seat | Score |
|---|---|
| Customer Researcher (demand) | 4/10 |
| Competitor Analyst (openness) | 3/10 |
| Product Strategist (MVP clarity) | 5/10 |
| Technical Feasibility (solo, low maintenance) | 6/10 |
| Business & Moat | 4/10 |
| Devil's Advocate (risk, 10 = likely to fail) | 8/10 |

## Spot-checks of sources

- **Resurf revenue on TrustMRR: confirmed.** $21,070 all-time and $4,523 in the last 30 days, updated 2026-12-14.
- **Lemon Squeezy shutdown: confirmed.** Its own pricing page says it takes no new sign-ups and closes 2027-03-31.
- **Safari in macOS 27 building extensions from a plain-language description: confirmed** as announced. The demo was a recipe-keeper extension, and the article says it's coming later this year.
- **mymind saving highlights as quote cards: partly confirmed.** Its help page confirms quote cards, but doesn't say they sit in the same grid as images.
- **Landing/Zeen shutdown: partly confirmed.** It raised $9M and shut down, but the article gives conflicting dates.
- **Cosmos revenue under $1K/month: not confirmed.** This is a third-party model from Adapty, not data from Cosmos.

## Strongest moat

**Distribution plus a recognisable look.** Kura can't build a moat from data, switching costs or network effects. Local-first and plain files give those up on purpose, and Resurf already has BYOK and MCP. What's left:
- The builder's X audience
- The Japanese-minimal look, which suits design Twitter
- Exported Spaces that carry a "made with Kura" mark, so every shared board advertises the app
- Search pages that catch people looking for alternatives, such as "Eagle alternative for Mac"

## Top 3 risks

1. **Second into a small market.** Resurf, the #1 Product of the Day with Kura's features already shipped, has made about $21k in a year, peaking near 116 sales a month. A later, cheaper copy would likely make about $1k a month at best, then decline.
2. **Taste collectors don't pay much.** Moodboard and read-later apps keep shutting down (Pocket, Omnivore, Landing/Zeen). Pinterest and Cosmos are free. Many people who save things never go back to them.
3. **Support costs that never stop on a one-time price.**
   - macOS re-asks for screen-capture permission about every month.
   - Article reading breaks as sites change.
   - iCloud sync conflicts with plain files are the builder's problem to solve.
   - Lemon Squeezy is going away, so payments and licences need rebuilding on Paddle or the App Store.

## 3 cheapest next steps (this week)

1. **Paid pre-order test.**
   - Post a 60-second X video of capturing and seeing the gallery, linked to a $24 pre-order page with Paddle checkout.
   - Promote it for 14 days on X, r/macapps and design communities.
   - Pass: 60+ paid pre-orders, with 20+ buyers saying they currently use Resurf, mymind, Eagle or Cosmos.
   - Kill or rethink: under 30.
   - Cost: a day of video work, plus Paddle setup.
2. **Headline A/B test.**
   - "Your visual inspiration gallery" against "Read it, keep the best of it".
   - Pass: one variant gets 25%+ of visitors to sign up, on 1,000+ visits.
   - If both are under 10%, neither framing stands out from Resurf.
3. **20–30 switcher calls.**
   - DM people who've posted about mymind's price, Pinterest filling up with AI images, Pocket alternatives, or owning Resurf or Eagle.
   - Pass: 10 or more take the call, and at least 6 of them say they'd *replace* their current tool at $19+.

## Assumptions made

- Native Swift app, Mac first. iPhone share-sheet capture comes early, and the full iPhone reader comes in v1.x.
- No backend. Articles are read on the device.

---

## Seat reports (summaries)

### Customer Researcher, 4/10
- **The pain is real but people put up with it.** In the HN Pocket-alternatives thread (126 points, 145 comments), people scattered across Wallabag, Instapaper, Raindrop and Readwise. Several said they never read what they save. No one asked for a visual gallery. https://news.ycombinator.com/item?id=44597668
- **People pay one-time prices here, but there are many near-identical indie apps:** Stash, SnapGrid, Morgue, Gathered, CaptainShot, AskPics and Inboard ($19.99).
- **Resurf's #1 launch** got about 302 upvotes, 575 followers and 1 review. Turning highlights into quote images already exists in Readwise and an Obsidian plugin.
- **Cosmos is an estimated <$1K/month** on 200K+ downloads (third-party estimate). Taste collectors seem to want it free.
- Reddit and X couldn't be searched directly.

### Competitor Analyst, 3/10
- **mymind already saves quotes as cards** and has a reading mode. Its main complaint is the price: $79–129 a year.
- **Resurf covers almost all of Kura v1 and v1.x.** Its highlights stay next to the source article. There's no evidence they become gallery cards, so that small gap is still open.
- **Crowded at every price:**

| App | Price | Notes |
|---|---|---|
| Eagle | $34.95 one-time | |
| Anybox | $49.99 lifetime | Native app, MCP |
| Karakeep | Free (open source) | ~31k stars on GitHub |
| Readwise Reader | $7.99–9.99/mo | |
| Cosmos | Free | |

### Product Strategist, 5/10
- **The hybrid makes the MVP muddier.** The built-in reader is the most maintenance-heavy part, and Resurf and Readwise are already strong there.
- **Recommendation:** a visual-only v1, plus a quote-capture shortcut that works in any app (select text, press the shortcut, get a quote card with its source). No reader in v1.
- **Core loop:** capture with a shortcut → move to a Space with one key → see a calm wall of your taste → see old saves again, or export and share a Space.
- **Aha metric:** 10+ items in a Space within 7 days, and the gallery opened on 3+ days. Target: 30% of installs (an estimate).
- **Cut from v1:** the reader, offline copies, AI, MCP, importers, tags, canvas, notes, the full iPhone app.

### Technical Feasibility, 6/10
- **Stack:** Swift/SwiftUI with AppKit, KeyboardShortcuts, ScreenCaptureKit, Readability.js in a hidden web view, Vision for OCR, SQLite full-text search, iCloud Drive, Sparkle 2. Minimum macOS 14 (estimate).
- **Build time:** about 32–47 days for the Mac MVP, 5–8 more for iPhone share-sheet capture, and 15–25 more for the full iPhone reader.
- **Running costs:** close to zero. About $22/month at 100 buyers a year and about $150/month at 1,000, mostly payment fees.
- **Risks:**
  - The monthly screen-capture permission prompt
  - Article reading slowly breaking as sites change
  - iCloud conflicts on edited metadata files
  - Lemon Squeezy shutting down, so licence keys must come from Paddle or the App Store

### Business & Moat, 4/10
- **Verified revenue of similar apps (TrustMRR):**

| App | All-time | Last 30 days |
|---|---|---|
| Resurf | $21k | $4.5k |
| MacMD Viewer | $14k | $544 |
| Ollamac Pro | $9k | $295 |

  The pattern is a launch spike, then decline.
- **Pricing:** a flat $19–29 with no update fee is the weakest model. Use a licence with 1–2 years of updates and a paid renewal.
- **Revenue targets:** $1k a month needs about 45 sales a month, and $5k needs about 225.
- **Getting users:** build in public on X, search pages, a launch week, then Setapp.

### Devil's Advocate, 8/10
- Second into a small market (Resurf numbers verified). The quote card is easy to copy.
- **Graveyard:** Pocket (2025), Omnivore (2024), Landing/Zeen (raised $9M, shut down), and Google Mixboard (reportedly ended, second-hand).
- **Apple risk:** Safari in macOS 27 can generate "save this" extensions from a description. Differentiating on taste is hard for a builder who doesn't use the product daily.
- **Test that would prove it wrong:** 60+ paid pre-orders at $24 in 14 days, with 20+ coming from users of competing apps. Under 30 means kill or rethink.

## Sources (selected)

- https://trustmrr.com/startup/resurf
- https://resurf.so
- https://www.lemonsqueezy.com/pricing
- https://news.ycombinator.com/item?id=44597668
- https://mymind.com/pricing
- https://mymind.helpscoutdocs.com/article/55-how-to-save-reading-highlights-quotes-in-mymind
- https://en.eagle.cool/store
- https://anybox.app
- https://github.com/karakeep-app/karakeep
- https://readwise.io/pricing
- https://readwise.io/changelog/textshots
- https://techcrunch.com/2025/05/22/mozilla-is-shutting-down-read-it-later-app-pocket
- https://www.netinfluencer.com/social-collaging-platform-closes-after-9m-in-funding-despite-creator-economy-pivot/
- https://9to5mac.com/2026/06/09/heres-everything-new-coming-to-safari-on-macos-27-golden-gate/
- https://adapty.io/paywall-library/cosmos/
- https://www.paddle.com/pricing
- https://tidbits.com/2024/08/19/apple-reduces-excessive-sequoia-permission-requests-shifts-to-monthly
- https://developer.apple.com/library/content/technotes/tn2336/_index.html
