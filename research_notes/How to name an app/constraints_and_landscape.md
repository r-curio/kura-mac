# Naming constraints for an indie Mac/iPhone app (2026) and naming in the "save, organize, recall" category

Research date: 2026-12-01. Budget-limited pass (~14 tool calls). Primary sources (USPTO, Apple, WIPO) are used for rules. Competitor facts come from news and vendor pages. Name classifications are my own analysis and are labeled as inferences.

---

## 1. Trademark basics for indie developers

### Takeaway
Strength runs fanciful > arbitrary > suggestive > descriptive > generic. Only the top three are easy to protect. A descriptive name such as "SaveIt" or "NoteKeeper" is weak and hard to defend, and a generic one cannot be registered at all. For an iOS/Mac app, clear the name in Class 9 (downloadable software) and Class 42 (SaaS / non-downloadable software) using the free USPTO, WIPO and EUIPO databases before you commit.

### Cited Findings
- USPTO spectrum, strongest to weakest:
  - **Fanciful**: invented words, e.g. Exxon, Pepsi.
  - **Arbitrary**: real words unrelated to the goods, e.g. Apple for computers.
  - **Suggestive**: hints at a quality, e.g. Coppertone.
  - **Descriptive**: e.g. "Creamy" for yogurt. Registrable only after acquiring distinctiveness, such as through long use.
  - **Generic**: e.g. "Bicycle". Not federally registrable.
  — [USPTO, Strong trademarks](https://www.uspto.gov/trademarks/basics/strong-trademarks)
- USPTO: "The stronger your trademark is, the more easily you can prevent others from using it without your permission"; "Weak trademarks can be difficult and costly for you to defend." — [USPTO](https://www.uspto.gov/trademarks/basics/strong-trademarks)
- USPTO also says to consider whether the public will remember, pronounce and spell the mark, and to check what it means in other languages if you sell abroad. — [USPTO](https://www.uspto.gov/trademarks/basics/strong-trademarks)
- USPTO trademark search (uspto.gov/SearchTrademarks) has an expert mode with field tags. `LD:true` limits results to live marks and `IC:` filters by international class, so a knockout query looks like `IC:(009 042)` with `LD:true`. Field tags cannot be combined with the drop-down or side filters. — [USPTO field tags handout](https://WWW.USPTO.GOV/sites/default/files/documents/TM-FederalTrademarkSearching-FieldTags-handout.pdf); [USPTO Getting Started Searching slides (2024)](https://www.uspto.gov/sites/default/files/documents/TM-GettingStartedSearching-slides-20240212.pdf)
- Only a "live" registration can be the basis for a USPTO refusal. — [USPTO searching basics slides](https://WWW.USPTO.GOV/sites/default/files/documents/TM-Federal-trademark-searching-basics-slides.pdf)
- USPTO materials say to search beyond the federal register as well: state databases, business-name registries, foreign databases and the internet (common-law use). — [USPTO searching basics slides](https://WWW.USPTO.GOV/sites/default/files/documents/TM-Federal-trademark-searching-basics-slides.pdf)
- Class 9 covers downloadable software and mobile apps. Class 42 covers SaaS and non-downloadable cloud software. Many products need both, and filing fees are charged per class. This is commercial-service guidance, not USPTO. — [SecureMark USA, 2026 guide](https://securemarkusa.com/?p=8536)
- WIPO Global Brand Database:
  - It is free and searches Madrid international marks plus many national and regional collections at once, by name, image or class. — [WIPO GBD](https://www.wipo.int/en/web/global-brand-database/index)
  - WIPO says it may not be exhaustive, so you should also check national registers. — [WIPO GBD FAQ](https://www.wipo.int/en/web/global-brand-database/faqs_branddb)
  - Automated querying is prohibited. — [WIPO GBD terms](https://www.wipo.int/web/global-brand-database/terms_and_conditions)
- Real indie example: the self-hosted bookmarking app **Hoarder** rebranded to **Karakeep** in April 2025 after an unresolved trademark dispute. The new name comes from an Arabic word for miscellaneous clutter, and hoarder.app redirects to karakeep.app. — [r/selfhosted announcement mirror](https://deddit.petersanchez.com/g/selfhosted@lemmy.world/p/92lLJ2Y59gwVgl6gmn-Hoarder-is-rebranding-to-Karakeep--rselfhosted)

### Inferences
- For a "save / organize / recall" app, candidates such as "Stash", "Keep", "Vault" or "Recall" are at best suggestive and near-descriptive. They are also already crowded in Class 9/42, so the likelihood-of-confusion risk is high. A coined word, or a real word arbitrary to the category, is both legally stronger and easier to make unique.
- Quick knockout workflow, about 30 minutes:
  1. USPTO expert search with `IC:(009 042) AND LD:true`, plus phonetic and spelling variants.
  2. WIPO GBD with a filter for classes 9 and 42.
  3. EUIPO eSearch / TMview if you plan EU sales.
  4. App Store search on iPhone, iPad and Mac.
  5. Google, GitHub and Product Hunt for common-law use.
  6. Domain and handle availability.
- Karakeep shows the most common failure: an evocative-descriptive English word ("Hoarder") ran into a conflict, and the fix was a coined name.

### Gaps
- I did not verify the current USPTO per-class fee from the USPTO fee schedule. The base fee changed in January 2025; check the schedule directly.
- I did not fetch EUIPO eSearch or TMview documentation. Both are free EU tools, from prior knowledge, but not cited here.
- I found no official USPTO guidance that defines a "knockout search". It is practitioner jargon for a quick preliminary screen.
- Canada (CIPO) database specifics were not researched.

---

## 2. Apple App Store naming rules

### Takeaway
The app name is 2–30 characters, the subtitle up to 30. Names must be unique across the store; App Store Connect blocks duplicates. Guideline 2.3.7 bans stuffing names with trademarks, popular app names or irrelevant keywords. When the bare name is taken, the common workaround is "Name: Descriptor" within 30 characters. If someone else holds a name you have trademark rights to, Apple's App Name Dispute form is the formal route.

### Cited Findings
- Guideline 2.3.7: "Choose a unique app name, assign keywords that accurately describe your app, and don't try to pack any of your metadata with trademarked terms, popular app names, pricing information, or other irrelevant phrases just to game the system. App names must be limited to 30 characters."
  - Subtitles "must follow our standard metadata rules and should not include inappropriate content, reference other apps, or make unverifiable product claims."
  - [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Guideline 2.3.8: the name and icons must be similar across contexts "to avoid creating confusion"; "For Kids" / "For Children" are reserved for the Kids Category. — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Guideline 4.1:
  - (a) Don't "make some minor changes to another app's name or UI and pass it off as your own."
  - (c) "You cannot use another developer's icon, brand, or product name in your app's icon or name, without approval from the developer."
  - [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Guideline 5.2.1: don't use third-party trademarks without permission, and no "misleading, false, or copycat representations, names, or metadata." — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Guideline 5.2.5: nothing "confusingly similar to an existing Apple product, interface (such as Finder), app…". In practice this argues against names that echo Apple's own apps, such as Notes, Freeform or Journal. — [Apple guidelines](https://developer.apple.com/app-store/review/guidelines/)
- App Store Connect, Name field:
  - It "must be at least two characters and no more than 30 characters."
  - It is editable until submission, and later only with a new version.
  - The subtitle "can't be longer than 30 characters."
  - [App Store Connect Help: App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information)
- Developer forums show App Store Connect rejecting names already used by another account (error "DUPLICATE.DIFFERENT_ACCOUNT"), even when the blocking app is not visible in App Store search. Names can stay locked for days after the owning record is renamed or deleted. — [Apple Dev Forums: name already being used](https://developer.apple.com/forums/thread/779686); [name still DUPLICATE.DIFFERENT_ACCOUNT 7 days after deletion](https://developer.apple.com/forums/thread/844943); [name still unavailable after it became free](https://developer.apple.com/forums/thread/711244)
- Name reservation: creating an app record in App Store Connect effectively claims the name. Forum threads ask how to reserve a name before release. — [Apple Dev Forums: reserve name](https://developer.apple.com/forums/thread/809402); [name reservation](https://developer.apple.com/forums/thread/706597)
- App Name Dispute form:
  - It is for a rights owner (or authorized agent) whose trademark is blocked by another app.
  - You give the EXACT title claimed, the platforms and the localizations, under penalty of perjury.
  - Apple shares your contact details with the other provider.
  - The page states no timeline, and does not say whether a registered trademark is required.
  - [Apple App Name Dispute](https://www.apple.com/legal/intellectual-property/dispute-forms/app-store/app-name-dispute.html); [App Store Content Dispute](https://www.apple.com/legal/intellectual-property/dispute-forms/app-store)
- Forum anecdote: a pending trademark helps little in a dispute, and one developer said registration could take about 8 months. — [Apple Dev Forums: app name/brand already used](https://developer.apple.com/forums/thread/691494) (anecdotal)

### Inferences
- With 30 characters for the name and 30 for the subtitle, a short coined name of 4–8 characters leaves room for an ASO descriptor. For example "Brand: Save & Find Anything" carries keywords in the name field while the brand stays distinctive.
- Create the App Store Connect record as soon as the name clears your checks. The record is the practical name lock, and it costs nothing beyond Developer Program membership.
- Uniqueness appears to be enforced across the whole store, not per platform. One Mac+iOS universal purchase means one name to clear.

### Gaps
- Apple does not publish whether name uniqueness is case- or punctuation-sensitive, how long a released name stays locked, or how the dispute process turns out. Forum evidence only.
- I found no Apple statement on whether an exact-match name with a different descriptor ("Recall" vs "Recall: Notes") is allowed. Developers report the colon pattern works, but I found no official confirmation.

---

## 3. Domain strategy in 2026

### Takeaway
A .com is no longer required. By the first half of 2025, 54% of YC and Techstars startups used a new TLD for their primary domain, and .ai alone was 28%. In this category .so, .app, .md, .io, .ai and .do are all normal (Notion started on .so, Obsidian uses .md). Verb-prefix .coms (get-, try-, use-) remain a common fallback.

### Cited Findings
- Identity Digital (Aug 5, 2025; sample of 4,000+ YC and Techstars startups, 2020 to June 2025):
  - **Primary domains**: 54% used an nTLD for their primary domain in the first half of 2025. nTLD use grew 50% over five years while legacy TLDs, including .com, fell 28%.
  - **.ai**: usage rose 300% from 2020 to June 2025; 28% of startups chose .ai in the first half of 2025.
  - **Exact brand match**: 85% of nTLD users used only their brand name, compared with 54% for .com. nTLD users had a 57% higher chance of securing their exact brand name.
  - **Verbs**: second-level domains containing verbs rose 67%, with examples getbluebook.com, tryoperand.com, startpinch.com and usemesh.com.
  - **Caveat**: the source is a registry operator with a commercial interest.
  - [Identity Digital](https://identity.digital/newsroom/the-rise-of-non-traditional-domains-in-tech-startups)
- Tom Tunguz (2021): the .com share among new startups fell from 89% (2007) to 64% (2020); .io entered the top 5. — [Tunguz, startup suffixes](https://www.tomtunguz.com/startup_suffixes/index.md)
- Notion started on notion.so and kept it as its primary domain even after acquiring the .com. — [Name.com blog](https://www.name.com/blog/why-many-startups-are-choosing-alternate-tlds)
- Namecheap reports over 50% of new startups don't use .com domains. — [Namecheap](https://www.namecheap.com/blog/why-many-startups-dont-use-com-domains)
- .ai costs more than .com to register and renew and has historically required a minimum 2-year registration; it is Anguilla's ccTLD. .app is a Google-run gTLD with mandatory HTTPS, roughly $20–40 a year. — [Namecheap .ai vs .com](https://www.namecheap.com/blog/should-i-choose-ai-or-com-for-my-ai-startup/); [dev.to .app vs .com](https://dev.to/julianneagu/app-vs-com-domains-the-complete-saas-founders-decision-framework-3hm0) (vendor/blog sources)
- Hostinger reports that among .tech domains registered in 2026, nearly 9 in 10 have no hyphens, numbers or get/try/my prefix. The sample is narrow. — [Hostinger](https://www.hostinger.com/my/tutorials/?p=138457)
- friend.com reportedly cost $1.8M, against a $2.5M raise, which shows what premium .com prices look like. — [Identity Digital](https://identity.digital/newsroom/the-rise-of-non-traditional-domains-in-tech-startups)

### Inferences
- Domain patterns seen in this category, from my prior knowledge and not re-verified in this session except where cited elsewhere in these notes:

  | Domain | Note |
  |---|---|
  | mymind.com | |
  | raindrop.io | |
  | savee.it | |
  | are.na | |
  | eagle.cool | |
  | cosmos.so | cited |
  | fabric.so | cited |
  | recall.it | cited, formerly getrecall.ai |
  | mem.ai | |
  | reflect.app | |
  | tana.inc | |
  | capacities.io | |
  | heptabase.com | |
  | readwise.io | |
  | getmatter.com | |
  | omnivore.app | |
  | glasp.co | |
  | saner.ai | |
  | supermemory.ai | |
  | limitless.ai / rewind.ai | |
  | screenpi.pe | |
  | karakeep.app | cited |
  | anytype.io | |
  | craft.do | |
  | bear.app | |
  | obsidian.md | |
  | logseq.com | |
  | notion.so → notion.com | |
  | dayoneapp.com | |

- So "real word + quirky TLD" (.so, .md, .do, .app, .na, .cool, .it) is the dominant pattern in this niche, and buyers here accept it.
- For a Mac/iOS app, .app fits the product and is cheap. .ai signals "AI memory" but costs more and may date badly. A get-/use-/try- .com is an acceptable bridge (Matter used getmatter.com, Recall used getrecall.ai).
- Recall's move from getrecall.ai to recall.it suggests prefixed domains get swapped out once a company can afford it. This is an inference; I did not confirm the date or reason for the change.

### Gaps
- No rigorous independent data on whether a non-.com hurts consumer app conversion.
- I found no data source specifically on .so or .md.

---

## 4. Naming landscape: competitors in save / organize / recall / PKM / AI-memory

### Takeaway
The category is saturated with cognition words: mind, brain, memory/mem, recall, remind. It is also saturated with storage words: keep, stash, vault, save, hoard/keep, mark, note. Several of the best-known brands escaped this by using arbitrary or poetic words (Obsidian, Bear, Raindrop, Cosmos, Fabric, Craft, Matter, Notion, Tana, Eagle) or coined words (Heptabase, Logseq, Karakeep, Anytype, Glasp, Readwise).

### Cited Findings (status and positioning)
- **mymind**: a private, minimal "scrapbook" for visual and saved content; Fabric's comparison page contrasts its own "workspace" with mymind. — [Fabric vs mymind](https://fabric.so/comparison/fabric-vs-mymind)
- **Fabric (fabric.so)**: an AI workspace to collect, connect and reason over notes, documents and sources. — [Fabric](https://fabric.so/comparison/fabric-vs-mymind)
- **Recall (recall.it)**: an AI knowledge base positioned for research and long-form media, with spaced-repetition quizzes. — [Recall](https://www.recall.it/compare/best-mymind-alternatives)
- **Saner.ai**: an AI note and assistant tool; it publishes Fabric-alternatives content. — [Saner blog](https://blog.saner.ai/best-fabric-alternatives)
- **Supermemory**: open-source AI platform to "collect, organize, and recall" knowledge. — [TopAI alternatives](https://topai.tools/alternatives/super-memory-ai) (aggregator)
- **Cosmos (cosmos.so)**: a visual inspiration platform and Pinterest alternative that imports Pinterest boards, Are.na channels and Tumblr. — [Cosmos llms.txt](https://www.cosmos.so/llms.txt); [TechRadar](https://techradar.com/computing/websites-apps/this-app-is-like-pinterest-if-it-were-cooler-and-ad-free); [Creative Bloq](https://creativebloq.com/design/social-media/what-is-cosmos-the-pinterest-alternative-for-creatives)
- **Savee**: ad-free visual bookmarking for creatives; image-only. — [Google Play listing](https://play.google.com/store/apps/details?id=it.savee.app); [AlternativeTo](https://alternativeto.net/software/savee)
- **Are.na**: a cross-medium creative research community of connected "blocks" and channels. — [AlternativeTo](https://alternativeto.net/software/are-na/); [Creative Bloq Pinterest alternatives 2026](https://www.creativebloq.com/creative-inspiration/the-best-pinterest-alternatives-in-2026)
- **Eagle**: a desktop (Mac/Windows) design asset manager. — [Creative Bloq](https://www.creativebloq.com/creative-inspiration/the-best-pinterest-alternatives-in-2026)
- Other names that recur on inspiration lists: Milanote, Pearltrees, Refern, Designspiration, Stacklist, Moodloom. — [Creative Bloq](https://www.creativebloq.com/creative-inspiration/the-best-pinterest-alternatives-in-2026); [AlternativeTo Moodloom](https://alternativeto.net/software/moodloom/)
- **Mem**: announced Nov 16, 2026 that it will shut down Jan 15, 2027, going read-only on Dec 18, 2026. — [help.mem.ai](https://help.mem.ai/); [zeli.app](https://zeli.app/story/50526537); [unite.ai](https://www.unite.ai/?p=520639)
- **Omnivore**: shut down in Nov 2024 after its team joined ElevenLabs. — [heise](https://heise.de/-9998733); [Seth Larson](https://buttondown.com/sethmlarson/archive/omnivore-is-shutting-down-soon-migrate-data-and)
- **Rewind / Limitless**: Limitless (formerly Rewind) was acquired by Meta (reported Dec 5, 2025), and the Rewind Mac app is being sunset. — [9to5Mac](https://9to5mac.com/2025/12/05/rewind-limitless-meta-acquisition/)
- **Hoarder → Karakeep**: rebranded over a trademark dispute in April 2025. — [announcement mirror](https://deddit.petersanchez.com/g/selfhosted@lemmy.world/p/92lLJ2Y59gwVgl6gmn-Hoarder-is-rebranding-to-Karakeep--rselfhosted)

### Inferences: name classification (my analysis)

| Name | Type | Theme / root |
|---|---|---|
| mymind | Compound, suggestive | **mind** (my + mind) |
| Mem | Clipped, suggestive | **memory** |
| Supermemory | Compound, descriptive-suggestive | **memory** |
| Recall | Real word, suggestive and near-descriptive | **recall/memory** |
| Rewind | Real word, suggestive | memory/time |
| Limitless | Real word, evocative | aspiration |
| Reflect | Real word, suggestive | thought |
| Saner | Real word, evocative | mind/sanity |
| Screenpipe | Compound, descriptive | tech/plumbing |
| Readwise | Compound, suggestive | read |
| Matter | Real word, arbitrary/punny | "what matters" |
| Omnivore | Real word, metaphor | consumption |
| Glasp | Coined (glass + grasp?) | grasp/highlight |
| Raindrop | Real word, arbitrary | nature |
| Savee | Coined from "save" | **save** |
| Karakeep (ex-Hoarder) | Coined compound | **keep** / hoard |
| Are.na | Coined/stylized real word ("arena") | space/place |
| Cosmos | Real word, evocative | space/universe |
| Eagle | Real word, arbitrary | animal |
| Fabric | Real word, metaphor | weaving/connection |
| Capacities | Real word, suggestive | mind/capacity |
| Heptabase | Coined compound | knowledge-base |
| Tana | Short real/coined word | arbitrary |
| Anytype | Coined compound | descriptive-ish |
| Logseq | Coined compound | log + sequence |
| Obsidian | Real word, arbitrary | mineral |
| Notion | Real word, suggestive | idea |
| Craft | Real word, suggestive | making |
| Bear | Real word, arbitrary | animal |
| Apple Notes | Descriptive | **note** |
| Day One | Phrase, evocative | time/journal |
| Milanote | Compound | **note** |
| Pearltrees | Compound, metaphor | nature/collection |

- **Overused territories**, strongly saturated:
  - **mind / brain / "second brain"**: mymind, Saner, countless "Brain" apps.
  - **memory / mem / recall / remind / rewind**: Mem, Supermemory, Recall, Rewind, MyMemo, Remind.ai.
  - **note**: Notion, Milanote, Apple Notes, plus many "Note" apps.
  - **save / keep / stash / hoard / vault / nest**: Savee, Karakeep, Hoarder, Google Keep, Pocket, plus countless "Stash" and "Vault" apps.
  - **mark / bookmark**: Raindrop's tagline territory, plus many "-mark" apps.
- **Trend signals**:
  - Several memory-named players have exited or been absorbed (Mem shutting down, Rewind sunset, Omnivore closed). The "memory" word does not by itself make a lasting brand.
  - "Recall" is now heavily contested: the Recall app, Microsoft Windows Recall, and Supermemory's "collect, organize, and recall" tagline.
- **Underused territories** in this category:
  1. Materials and minerals beyond Obsidian, and craft and textile metaphors beyond Fabric (loom, weave, thread, quilt, mosaic, kiln).
  2. Natural phenomena and animals, sparsely used: Raindrop, Bear, Eagle, Omnivore. Birds known for caching (magpie, corvid, jay, squirrel) carry a "collecting" meaning without saying "save". Check for existing "Magpie" apps first; this may be busier than it looks.
  3. Places and containers that are not "vault" or "nest": cabinet, atlas, almanac, studio, attic, drawer. "Cabinet of curiosities" (Wunderkammer) is an underused fit for inspiration-saving.
  4. Light, optics and seeing (lens, prism, glint), which suits visual inspiration.
  5. Short coined words of 4–6 letters with no semantic root (Tana-style). These are the strongest legally and leave room in the App Store name for a descriptor.
  6. Non-English roots, as Karakeep did with Arabic. Check meanings across languages, per USPTO advice.
- **Practical rule**: avoid any name whose root is in the saturated list above. Even if it is free on the App Store, it will be weak under trademark law (suggestive to descriptive in Class 9/42) and lost in App Store search.

### Gaps
- I did not verify each competitor's current domain or App Store listing name in this session. The domain table in section 3 is from prior knowledge.
- I did not search app-store or USPTO density for specific candidate roots (e.g. how many live Class 9 marks contain "MIND" or "STASH"). That would quantify saturation.
- No independent source discusses naming trends in this specific category. The theme classification is my own analysis.
- I did not research Glasp's name origin; the "glass + grasp" reading is a guess.
