# Phase 2a — composite candidates

Phase 1 inventoried atoms and single rows: one bar, one row, one callout, one
gauge. This survey looks one level up, at the screens and sections a kit
*assembles* from several pieces, and that every other kit rebuilds by hand with
a different shape. The four area units render whatever this file puts in their
area; `GalleryRegistry.swift` is untouched here.

## The test

A candidate is a composite when all three hold:

1. **It owns layout and ordering of at least two distinct pieces.** The pieces
   are of different kinds (art, a lifecycle line, a status row, a notice, an
   action), and the candidate decides which comes first, which are conditional,
   and how they are grouped. A candidate that repeats one row type is a list,
   not a composition.
2. **A second kit has an equivalent with a different shape.** Different order,
   different container (section vs card vs screen), or a different set of
   conditional pieces. If two kits build the same thing the same way, it is one
   component rendered twice, not a composite.
3. **It is a screen or a section, not an atom.** The pieces it assembles are the
   Phase 1 candidates; the composite is the arrangement of them.

A composite is not "a screen". A settings screen that is an open-ended list of
kit-specific sections has no shared arrangement to lift, and is excluded (see
the last section).

## The artwork contract (applies to every candidate below)

Every composite takes a **required device image and a required fallback image**:

- both parameters are non-optional and have **no default argument**, so a kit
  that forgets either one fails to compile;
- no `Image?` appears anywhere in a composite API, and no `nil` fallback is
  expressible;
- the fallback is what renders when the kit's bundle lacks the artwork. Today
  that decision is made four different ways, and mostly not where you can see
  it: `G7StepFigure` falls back to `sensor.fill` at the call site
  (`G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift:101`),
  `LibreLoopApplySensorView` falls back to `figure.arms.open`
  (`LibreLoop/LibreLoopUI/Views/LibreLoopApplySensorView.swift:80`), SyaiKit
  hides the fallback inside an `Image` initializer that returns
  `sensor.tag.radiowaves.forward` when the asset is missing
  (`SyaiKit/SyaiKitUI/Utils/Image.swift:17`), and AccuChekKit's same-named
  initializer calls `fatalError` instead
  (`AccuChekKit/AccuChekUI/Utils/Image.swift:6`), so a missing asset is a crash.
  Making both images required puts the choice at each call site, where the
  review can see it, and removes the hidden default and the crash.

The sketches below are signatures, not implementations. They are deliberately
narrow: the kit keeps its copy, colours and thresholds, and passes them in.

## The slot rule

The review named the trade: a configurable component costs a change per setting
and buys nothing. If every row a kit can show is a parameter, then a kit that
gains or loses a setting forces a change to TesseraUI, a new render and a new
review - and the component is no more reusable for it. So every surviving
composite keeps only what it cannot render without:

- its subject, and
- the required device image and the required fallback image.

Everything a kit might add or drop is a slot: a trailing `@ViewBuilder`
closure, an array of rows, or a labelled slot the kit fills. The composite
places the slots in the order it owns; the kit decides whether each one exists
and what it contains. Adding a setting is then the kit's edit, never a change
to TesseraUI. The `apiSketch` of each candidate below shows this: the required
parameters are the subject and the two images, and the rest are defaulted
slots. A `// slots:` line in each sketch lists what a kit can add or remove.

- **slots:** `DeviceStatusSection` accepts a lifecycle line, a list of notices, and the destructive end action; each is optional and the kit decides whether it exists.
- **slots:** `PumpManageSection` accepts a lifecycle line (MedtrumKit's patch), the actions area (DanaKit's grid or OmnipodKit's and MedtrumKit's rows), the sync row, and the configuration rows; every one is optional.
- **slots:** `OnboardingWelcome` accepts the explanation paragraphs, a notice, the placement-guide affordance, the vendor-app block, the primary continue and the cancel; the kit fills whichever it has.
- **slots:** `PlacementGuide` accepts any number of pages and each page's note, plus the footer (page dots, back/next, done); pager or one long list is the kit's choice.
- **slots:** `LoginScreen` accepts the form fields (including a region picker), the account options, the inline error region, the submit with its spinner, the skip or cancel, and the legal footnote.
- **slots:** `AccountSection` accepts extra rows, the lockout notice, the sharing rows and their footer, the destructive sign out, and the explanatory footnote.

## Candidate count per area

| area | candidates | ids |
|---|---|---|
| status | 1 | `composite-device-status-section` |
| manage | 1 (registered as 3 kit shapes) | `composite-pump-manage-section` (DanaKit), `composite-omnipod-manage-section`, `composite-medtrum-manage-section` |
| onboarding | 2 | `composite-onboarding-welcome`, `composite-placement-guide` |
| account | 2 | `composite-login`, `composite-account-section` |
| other | 0 | — |
| **total** | **6** | |

No real candidate failed to fit the four named areas, so no `other` area was
added. The two account candidates are the ones the review named: the login
screen is `composite-login`, and the post-login account surface is
`composite-account-section`.

The manage count is the survey's, not the registry's: the one composition is
registered once per kit shape because snapshots are keyed by candidate id, so
`composite-pump-manage-section` is DanaKit's assembly and the other two ids are
OmnipodKit's and MedtrumKit's assemblies of the same four pieces. They are one
candidate in the survey and three entries in the registry, by design.

| id | area | title | kits with evidence |
|---|---|---|---|
| `composite-device-status-section` | status | Device status section | SyaiKit, G7SensorKit, AccuChekKit, OmnipodKit, MedtrumKit |
| `composite-pump-manage-section` | manage | Pump management section | DanaKit, OmnipodKit, MedtrumKit |
| `composite-onboarding-welcome` | onboarding | Onboarding welcome | SyaiKit, AccuChekKit, G7SensorKit, LibreLoop, MedtrumKit |
| `composite-placement-guide` | onboarding | Placement and apply guide | G7SensorKit, LibreLoop, SyaiKit, AccuChekKit, MedtrumKit |
| `composite-login` | account | Login screen | SyaiKit, G7SensorKit |
| `composite-account-section` | account | Account section | SyaiKit, G7SensorKit |

---

### composite-device-status-section

- **title:** Device status section (hero, lifecycle, status, notices)
- area: status
- **Pieces it assembles, in order:**
  1. device hero image, full width, fixed height (required image + required
     fallback);
  2. lifecycle line: countdown or warmup numbers plus a progress bar, or a
     connecting spinner, or an expired line;
  3. status row: icon, bold title, secondary message;
  4. conditional notice rows: official app connected, account locked out,
     sensor issue, time change, simulated device;
  5. conditional destructive row: end sensor / deactivate pod.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift:13` | `statusSection` | one `Section`: image (150pt) → `sensorLifecycleRow` → `sensorStatusRow` → `officialAppConnectedRow?` → `endSensorRow?` → `accountLockedOutRow?` |
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView+Status.swift:43` | `sensorLifecycleRow` | switches on `cgmState` to no-sensor / connecting / warmup / active / expired, each with its own bar |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift:665` | `sensorCard` | image → progress label + remaining time + `G7LifecycleBar` → "Last reading" value + age, all inside a `VStack`, with the image dimmed when the session is over |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift:64` | `body` | `sensorCard` and `sessionMessage` in a first `Section`, then a separate `sensorSection` (`:248`) carrying the warnings, identity rows and pairing actions |
  | AccuChekKit | `AccuChekKit/AccuChekUI/Views/Settings/SettingsView.swift:47` | `body` | one `Section`: image (150pt) + `sensorStateInformation` (`:255`) in a `VStack`, then `sensorStatusRow` (`:167`) |
  | OmnipodKit | `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift:273` | `body` | one `Section`: test-beep button → `headerImage` (`:263`) → `lifecycleProgress` (`:72`) → `deliveryStatus` + `reservoirStatus` (`:112`, `:177`) → fault text → `notice` |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift:56` | `body` | `VStack { PumpImage; patchLifecycle }` → delivery + reservoir pair → time-change, grace-period and hourly/daily-max notices |

- **Why it is a composite rather than a component:** it is the one place that
  decides *what a device's status area contains and in what order* — art first,
  then how long the session has left, then whether the device is reachable,
  then anything exceptional, then the way out. The kits disagree on the
  container (Syai and AccuChek put everything in one `Section`; G7 splits the
  card from the sensor section; Omnipod mixes actions into the same section;
  Medtrum puts the lifecycle inside the image `VStack`) and on which notices
  exist, which is exactly the duplication being lifted. `status-row`,
  `lifecycle-bar` and `error-summary` are the pieces it places, not the thing
  itself.
- **apiSketch:**

  ```swift
  // Only the subject and the two images are required: omitting an image is a
  // compile error, not a silent blank.
  DeviceStatusSection(
      status: DeviceStatus,                            // subject: icon, title, message
      deviceImage: Image,                              // required
      deviceFallback: Image,                           // required
      lifecycle: (@ViewBuilder () -> some View)? = nil, // slot: countdown, warmup, spinner
      notices: [DeviceNotice] = [],                    // slot: any notices, in the kit's order
      endAction: (() -> Void)? = nil                   // slot: destructive way out
  )
  // slots: lifecycle line, notices, end action
  ```

- **Stays kit-specific:** colour thresholds, the warmup/expiry copy, the
  remaining-time formatting (G7's two-unit "9 days 3 hr" vs Syai's 28pt
  day/hour numbers), the image height, and which notices a kit can raise.
- **Rendered by:** `status-area`; snapshots `composite-device-status-section.light.png`
  and `.dark.png`.

---

### composite-pump-manage-section

- **title:** Pump management section (summary, action grid, sync, configuration)
- area: manage
- **Pieces it assembles, in order:**
  1. pump hero image plus the delivery/reservoir summary pair (required image +
     required fallback);
  2. action affordances: suspend/resume and the manual temp basal entry, in a
     grid in DanaKit and as rows in OmnipodKit and MedtrumKit;
  3. sync row: sync data, reconnect/disconnect, last sync, and the
     reservoir/cannula/battery ages where the kit has them;
  4. configuration rows: insulin type, delivery speed, refill, notification and
     beep settings, pump time.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | DanaKit | `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift:170` | `body` | hero pump image + `deliveryStatus` + `reservoirStatus` + time-change notice, then the Manage, Sync and Configuration sections |
  | DanaKit | `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift:203` | Manage `Section` | `LazyVGrid` of two `pumpManagementActionCard` tiles: suspend/resume, and stop temp basal or set manual temp basal (sheet) |
  | DanaKit | `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift:665` | `pumpManagementActionCard` | icon, footnote title, rounded card background — the tile the grid places |
  | DanaKit | `DanaKit/DanaKitUI/Views/Settings/DanaKitSettingsView.swift:257` | Sync `Section` | sync pump data, reconnect/disconnect with a reminder sheet, connection status, last sync, insulin/cannula/battery age |
  | OmnipodKit | `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift:376` | Actions `Section` | suspend/resume row (`:234`), or the single pair-and-prime action when there is no pod; manual temp basal row (`:206`) and deactivate in following sections |
  | OmnipodKit | `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift:551` | Configuration `Section` | notification settings, confidence reminders, silence pod, insulin type, then pump time and diagnostics |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift:155` | Manage `Section` | suspend/resume, stop temp basal, sync patch data (`:202`), manual temp basal (`:217`), activate patch, disconnect/reconnect, last sync and connection status |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Settings/MedtrumKitSettings.swift:503` | `reservoirStatus` | reservoir gauge plus units, the pair partner of `deliveryStatus` (`:528`) above the manage section |

- **Why it is a composite rather than a component:** the section owns the
  decision that delivery actions come before sync, and that sync comes before
  configuration, and it conditionally swaps the temp-basal affordance for a
  stop/cancel affordance while a temp basal runs. The kits disagree on the
  container of the actions (DanaKit's card grid, OmnipodKit's and MedtrumKit's
  plain rows) and on where the reservoir summary lives, so this is arrangement,
  not a single reusable control. `action-cards` is one piece of it; `temp-basal`
  is another.
- **apiSketch:**

  ```swift
  // Only the subject and the two images are required.
  PumpManageSection(
      summary: PumpSummary,                            // subject: delivery + reservoir + colour
      deviceImage: Image,                              // required
      deviceFallback: Image,                           // required
      lifecycle: (@ViewBuilder () -> some View)? = nil,      // slot: MedtrumKit patch line
      actions: (@ViewBuilder () -> some View)? = nil,        // slot: DanaKit grid or rows
      sync: (@ViewBuilder () -> some View)? = nil,           // slot: sync and link rows
      configuration: (@ViewBuilder () -> some View)? = nil   // slot: the kit's settings
  )
  // slots: lifecycle, actions (grid or rows), sync, configuration
  ```

- **Stays kit-specific:** pump artwork and hero height, which configuration rows
  exist, the temp-basal rate limits, the disconnect-reminder options, and the
  alert and beep vocabularies.
- **Rendered by:** `manage-area` as three registered kit shapes:
  `composite-pump-manage-section` (DanaKit), `composite-omnipod-manage-section`
  and `composite-medtrum-manage-section`, each with its own light and dark
  snapshot.

---

### composite-onboarding-welcome

- **title:** Onboarding welcome (hero, explanation, placement/help, continue)
- area: onboarding
- **Pieces it assembles, in order:**
  1. device hero image (required image + required fallback);
  2. title and one or two explanation paragraphs;
  3. conditional warning or notice (expired sensor, "before you begin");
  4. secondary affordance into the placement or help guide;
  5. primary continue / pair action;
  6. cancel, in the toolbar or below the primary action.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiOnboardingView.swift:17` | `body` | `List` with one `Section`: sensor image (150pt) + "Before you begin" + explanation; below it a `VStack` with secondary Placement Guide then primary Continue |
  | AccuChekKit | `AccuChekKit/AccuChekUI/Views/Onboarding/OnboardingView.swift:9` | `body` | same shape: one `Section` with sensor image and the expiry warning, then secondary Placement Guide and primary Continue |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7StartupView.swift:22` | `body` | title → g7 image (120pt) → explanation → `Spacer` → primary Pair Sensor → a secondary block with its own heading, button and footnote → Cancel |
  | LibreLoop | `LibreLoop/LibreLoopUI/Views/LibreLoopApplySensorView.swift:8` | `body` | hero image (`:63`) → title → two instructions → help button → compact not-Abbott notice → primary Next, with Cancel in the toolbar |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Onboarding/OnboardingWelcomeView.swift:9` | `body` | `List` with `PumpImage` + one sentence, then a single primary Continue; no secondary affordance |

- **Why it is a composite rather than a component:** it is the screen that
  decides the order of "what this device is", "what you are about to do", "the
  optional way in to the guide", and "go". Two kits make the guide affordance
  secondary and one folds it into the next screen; one has no guide affordance
  at all and one has a second, longer "use the vendor app instead" block. The
  pieces (`guide-carousel` behind the button, `callout` for the notice) are
  Phase 1 components; the composition is not.
- **apiSketch:**

  ```swift
  // Only the subject and the two images are required.
  OnboardingWelcome(
      title: Text,                                     // subject
      deviceImage: Image,                              // required
      deviceFallback: Image,                           // required
      content: (@ViewBuilder () -> some View)? = nil,  // slot: explanation, notice, vendor app
      actions: (@ViewBuilder () -> some View)? = nil   // slot: guide, continue, cancel
  )
  // slots: explanation, notice, vendor-app block, guide affordance, continue, cancel
  ```

- **Stays kit-specific:** the artwork, the copy, whether the secondary
  affordance exists, and the toolbar vs bottom placement of cancel.
- **Rendered by:** `onboarding-area`; snapshots
  `composite-onboarding-welcome.light.png` and `.dark.png`.

---

### composite-placement-guide

- **title:** Placement and apply guide (figure, step card, callout, pager)
- area: onboarding
- **Pieces it assembles, in order, per page:** step figure (required image +
  required fallback) → section label ("STEP 2", "APPLY OVERPATCH") → step title
  or counter → body text → optional note or caution callout. Around the pages:
  page indicator, and Done/Continue.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift:180` | `G7ApplyStepsView` | `TabView` page style over `G7ApplyStepCard`, Done in the toolbar |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift:201` | `G7ApplyStepCard` | figure (`:101`) → section caption → title → body → optional `info.circle` note |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Onboarding/G7ApplySensorView.swift:126` | `G7ApplySensorView` | the entry screen: in-the-box figure, title, two paragraphs, info row, "How to Apply a Sensor" button that presents the pager, primary "Sensor Is On, Continue" |
  | LibreLoop | `LibreLoop/LibreLoopUI/Views/LibreLoopApplyHelpPagerView.swift:45` | `LibreLoopApplyHelpPagerView` | `TabView` page style over `HelpStepCard`, Done in the toolbar |
  | LibreLoop | `LibreLoop/LibreLoopUI/Views/LibreLoopApplyHelpPagerView.swift:78` | `HelpStepCard` | figure with asset/symbol switch → tracked title → centred body → optional note; no callout box |
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift:19` | `body` | `TabView` of `stepView(index)` with `indexDisplayMode: .never`, custom dot footer (`:156`) and a back/next pair |
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiSensorPlacementView.swift:196` | `stepCard` | step label → image row → body → `callout` (`:254`) with bullets |
  | AccuChekKit | `AccuChekKit/AccuChekUI/Views/Onboarding/SensorPlacementView.swift:3` | `SensorPlacementView` | one `List` of six `Section`s, each header "Step N" / "Important", each with image row + body; no pager |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Onboarding/PatchInstructions.swift:378` | `PatchStepsPagerView` | `TabView` page style over `PatchStepCard` (`:440`): figure → section label → title → body → key-point notes, with a Next/Done button and Done in the toolbar |
  | MedtrumKit | `MedtrumKit/MedtrumKitUI/Views/Onboarding/PatchActivationView.swift:10` | `PatchActivationView` | a single overview page (`PatchOverviewContent`, `PatchInstructions.swift:282`) plus the steps pager (`:57`) |

- **Why it is a composite rather than a component:** `guide-carousel` is the
  paging chrome and nav buttons, already reviewed. This candidate is the whole
  guide *surface*: it places the figure, the section label, the title, the body
  and the note in a fixed order, chooses whether the note is a callout box or a
  footnote, and chooses whether the guide is a pager (G7, LibreLoop, Syai,
  Medtrum) or one long scrolling list of sections (AccuChek). The kits already
  duplicate the whole arrangement, not just the dots.
- **apiSketch:**

  ```swift
  // Only the page list and the two images are required.
  DevicePlacementGuide(
      deviceImage: Image,                             // required: the entry hero
      deviceFallback: Image,                          // required
      pages: [DeviceGuidePage],                       // the subject: any number of steps
      footer: (@ViewBuilder () -> some View)? = nil   // slot: dots, back/next, done
  )
  // slots: page count and copy, each page note, footer (dots, back/next, done)

  struct DeviceGuidePage {
      let section: Text        // STEP 2 or APPLY OVERPATCH
      let title: Text
      let body: Text
      let note: Text?          // slot: note or caution, rendered as the kit chooses
      let image: Image         // required: the step illustration
      let fallback: Image      // required
  }
  ```

- **Stays kit-specific:** every illustration, the step copy, the section labels,
  whether notes are boxed callouts or plain footnotes, and pager vs list.
- **Rendered by:** `onboarding-area`; snapshots
  `composite-placement-guide.light.png` and `.dark.png`.

---

### composite-login

- **title:** Login screen (form, account options, error region, actions)
- area: account
- **Pieces it assembles, in order:**
  1. header mark and title (required image + required fallback);
  2. credential form: email or username, password, and a region/server picker
     where the service needs one;
  3. account options: "keep me logged in" or equivalent, with its explanatory
     footer;
  4. inline error / failure region, above the submit action;
  5. primary submit with an in-button busy spinner;
  6. secondary action: skip ("Not Now") or cancel;
  7. help or legal footnote where the kit has one.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Onboarding/SyaiLoginView.swift:17` | `body` | `ScrollView`: header (`:107`, circle + person glyph + title) → email/password card → keep-logged-in card with a long footnote → error card (`:68`) → bottom `safeAreaInset` Log In with spinner (`:85`) → Cancel toolbar (`:100`) |
  | SyaiKit | `SyaiKit/SyaiKitUI/ViewModels/Onboarding/SyaiLoginViewModel.swift:14` | `SyaiLoginViewModel` | owns `email`, `password`, `keepLoggedIn`, `isBusy`, `errorMessage` (`:18`), `canSubmit` (`:31`) and `submit()` (`:40`) |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Share/G7ShareSignInView.swift:35` | `body` | `List`: explanation `Section` → form `Section` (username, password, region `Picker`) with the error in its `footer` (`:61`) → bottom `safeAreaInset` (`:69`) Sign In and optional Not Now → nav title |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/Share/G7ShareSignInView.swift:31` | `canSubmit` | gates the submit button; the failure path sets `errorMessage` and keeps the form |

- **Why it is a composite rather than a component:** the reviewed
  `account-login` component is the two fields and the button. The screen around
  it is the composition the review named: a header mark, the form, the account
  options and their consequence ("your password is kept in the Keychain" vs
  "never stored"), an error region that sits in a different place in each kit
  (a red card above the button in Syai, the form section's footer in G7), and a
  skip/cancel affordance that only exists when the login is optional. The
  ordering is the product decision, and both kits made it differently.
- **apiSketch:**

  ```swift
  // Only the subject and the two images are required.
  DeviceLoginScreen(
      title: Text,                                    // subject
      providerImage: Image,                           // required: the provider's mark
      providerFallback: Image,                        // required
      form: (@ViewBuilder () -> some View)? = nil,    // slot: fields, region picker
      error: (@ViewBuilder () -> some View)? = nil,   // slot: inline failure region
      actions: (@ViewBuilder () -> some View)? = nil, // slot: submit with spinner, skip
      footer: (@ViewBuilder () -> some View)? = nil   // slot: legal or help footnote
  )
  // slots: form fields, account options, error region, submit, skip/cancel, legal footnote
  ```

- **Stays kit-specific:** the provider mark, the copy around what happens to the
  password, whether a region picker exists, and whether the login is skippable.
- **Rendered by:** `account-area`; snapshots `composite-login.light.png` and
  `.dark.png`. The reviewed `account-login` candidate and its snapshots stay
  exactly as they are — this is a new candidate beside it.

---

### composite-account-section

- **title:** Account section (identity, session, lockout, sharing, sign out)
- area: account
- **Pieces it assembles, in order:**
  1. header/identity rows: account email or username (required image + required
     fallback);
  2. session state: signed in until a date, or active/expired;
  3. conditional lockout or upload-failure notice, with the re-authenticate
     action;
  4. data sharing rows: tier choice or upload status, with its footer;
  5. destructive sign out / log out, behind a confirmation;
  6. explanatory footer where the kit has one.
- **Evidence:**

  | kit | source | symbol | how it is assembled |
  |---|---|---|---|
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Settings/SyaiAccountView.swift:69` | `body` | `List`: identity + session rows → lockout notice and "Sign In Again" (`:89`) → Data Sharing radio rows with footer (`:105`) → Log Out with an `Alert` confirmation (`:124`, alert built at `:57`) |
  | SyaiKit | `SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView.swift:138` | `accountSection` | the entry row shape: account email + chevron, a warning glyph when locked out, or a Login row when signed out |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift:523` | `shareSection` | the section shape: account row → last upload → upload-problem warning (`:537`) or "waiting for the first reading" → Sign Out (`:548`); when signed out, a Sign In button and a footnote instead |
  | G7SensorKit | `G7SensorKit/G7SensorKitUI/Views/G7SettingsViewModel.swift:160` | `signInToShare` / `signOutOfShare` (`:165`) | the state transitions the section reflects |

- **Why it is a composite rather than a component:** the same account state is
  rendered as a whole screen by Syai and as one section inside a settings list
  by G7, and Syai also renders a third, collapsed entry-row shape in its
  settings. Each decides independently whether the session date, the lockout
  notice, the sharing control and the destructive action are visible, and in
  what order. That conditional assembly is the composite; the rows themselves
  are `status-row`/`choice-list`/`error-summary`.
- **apiSketch:**

  ```swift
  // Only the subject and the two images are required.
  DeviceAccountSection(
      account: DeviceAccount,                         // subject: identity + session state
      providerImage: Image,                           // required: provider or account mark
      providerFallback: Image,                        // required
      rows: (@ViewBuilder () -> some View)? = nil,    // slot: extra kit rows
      notice: (@ViewBuilder () -> some View)? = nil,  // slot: lockout or upload failure
      sharing: (@ViewBuilder () -> some View)? = nil, // slot: sharing rows + footer
      signOut: (() -> Void)? = nil,                   // slot: destructive action
      footnote: (@ViewBuilder () -> some View)? = nil // slot: explanatory footnote
  )
  // slots: extra rows, lockout notice, sharing rows, sign out, footnote
  ```

- **Stays kit-specific:** the provider, the sharing tiers, the upload-status
  vocabulary, and the sign-out consequences copy.
- **Rendered by:** `account-area`; snapshots
  `composite-account-section.light.png` and `.dark.png`.

---

## What is NOT a composite, and why

Recorded so the boundary is visible, not so these are removed from Phase 1.

| not a composite | why |
|---|---|
| `lifecycle-bar`, `status-row`, `status-display`, `error-summary`, `callout`, `card` | Each is one piece with one layout. They are the pieces the composites above place. |
| `reservoir`, `temp-basal`, `insulin-type`, `choice-list`, `action-cards`, `setup-complete` | One control or one repeated row type. `action-cards` is a grid of one tile type; the *manage section* is what orders it against the summary, sync and configuration. |
| `guide-carousel` | The paging chrome and nav buttons only. `composite-placement-guide` is the page content and the flow around it. |
| `scanner-discovery`, `scanner-pairing` | A list of one row type, and one progress/error composition. Their surrounding screens are navigation shells that add no shared arrangement. |
| `calibration-flow` | Its pages are single-purpose and sequenced by a state machine in the view model, not by a layout. The kits' calibration pages do not share a page arrangement, so lifting it would lift driver state, not UI. It stays a reviewed component. |
| `account-login` | The reviewed form (two fields plus a button). `composite-login` is the screen around it; the two coexist and the reviewed candidate is not renamed or re-recorded. |
| Sensor information sections, e.g. `G7SettingsView.sensorSection` (`G7SensorKit/G7SensorKitUI/Views/G7SettingsView.swift:248`), AccuChek's "Sensor information" `Section` (`AccuChekKit/AccuChekUI/Views/Settings/SettingsView.swift:89`), Syai's `sensorInformationSection` (`SyaiKit/SyaiKitUI/Views/Settings/SyaiSettingsView.swift:90`) | A flat list of label/value rows of one type, with conditional inclusion but no ordering of distinct pieces. A list, not a composition. |
| Configuration sections made of `NavigationLink` rows, e.g. OmnipodKit's Configuration section (`OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniSettingsView.swift:551`) | Repeated one row type, each row navigating away. The only ordering is the order the kit's settings happen to be in. |
| Whole settings screens (`G7SettingsView`, `OmniSettingsView`, `DanaKitSettingsView`, `MedtrumKitSettings`, `SettingsView`) | The host list. Its content is an open-ended, kit-specific sequence of sections; the shared arrangement is captured by the status and manage composites, not by the screen. |
| Reservoir HUD views (`DanaKit/DanaKitUI/Views/DanaKitReservoirView.swift`, `OmnipodKit/OmnipodKit/PumpManagerUI/Views/OmniReservoirView.swift`) | `UIKit` `LevelHUDView` subclasses: one gauge with a caption, not a SwiftUI layout. |
| Pairing-success / setup-complete pages | A single hero, a message and one button; `setup-complete` already covers the shared part. |

## Hand-off

Ids are review keys: do not rename them, and snapshot names are
`__Snapshots__/<id>.light.png` / `.dark.png`.

- `status-area`: `composite-device-status-section`
- `manage-area`: `composite-pump-manage-section` (DanaKit),
  `composite-omnipod-manage-section`, `composite-medtrum-manage-section`
- `onboarding-area`: `composite-onboarding-welcome`, `composite-placement-guide`
- `account-area`: `composite-login`, `composite-account-section`

Every new candidate is registered with kind composite, a recorded verdict, a
provenance comment naming the real symbol, and a specimen that either renders
the kit's own view (Tier A) or recomposes it with fixed data (Tier B) when the
composition is private or needs a live manager.
