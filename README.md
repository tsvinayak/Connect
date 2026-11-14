# ANSAL · Medical Candidate & Recruiter Workspace (`zerotonin_candidate`)

A specialized candidate management workspace and CRM tailored for medical talent acquisition agents and recruiters placing doctors into hospital vacancies across India (specifically optimized for Kerala districts).

---

## 🎯 Dual Architecture: Hybrid Android + Native Flutter/Dart

This repository provides **both**:
1. **The Native Android APK / Hybrid Web Architecture** (`android/` + `src/`) reconstructed directly from the provided APK.
2. **The Modern Native Flutter / Dart Application** (`flutter_app/`) offering 100% native Flutter widgets, reactive state management, design tokens, and typed models.

---

## 🎨 UI/UX Design System & Tokens (Reconstructed from APK)

| Token Type | Value / Specification | Usage / Screen Context |
| :--- | :--- | :--- |
| **Primary Brand** | `#12665B` (Deep Teal) | App headers, active chips, primary CTAs, vector icon |
| **Accent Green** | `#0D8979` | Active buttons, progress indicators |
| **Background** | `#F4F7F6` (Pale Mint-Gray) | App scaffold, main canvas |
| **Surface Cards** | `#FFFFFF` with `#E0E8E2` border | Candidate cards, panels, modal dialogs (Radius: 18-24px) |
| **Gold Badge** | `#FAF2DE` bg, `#A3893D` text | `★ Plus` doctors, `✦ ELITE` vacancies |
| **Red Badge** | `#FBECE6` bg, `#B76C4E` text | `DO NOT CALL` flag, `Overdue` tasks |
| **Neutral Badge** | `#EEF3F5` bg, `#697D85` text | Unverified `Doctor` tag, inactive chips |
| **Floating Nav** | `#FFFFFF` with blur + `#176B5C` shadow | Floating pill navigation (Radius: 42px) with gradient active tab |

---

## 📱 Flutter / Dart Screens Implementation (`flutter_app/`)

```
flutter_app/
├── lib/
│   ├── main.dart                          # App entry point, WillPopScope back-stack bridge
│   ├── theme/
│   │   └── app_theme.dart                 # Color tokens, CardTheme, AppBarTheme, typography
│   ├── state/
│   │   └── app_state.dart                 # Central ChangeNotifier state engine & back navigation
│   ├── models/                            # Strongly-typed immutable entities
│   │   ├── doctor.dart                    # Doctor profile with intent & DNC safety flags
│   │   ├── job.dart                       # Hospital vacancy with Kerala district resolver
│   │   ├── associated_job.dart            # Doctor-Job association pipeline & team notes
│   │   ├── task_item.dart                 # Scheduled task with due IST timestamp
│   │   └── call_record.dart               # Phone call outcomes & script completion
│   ├── widgets/
│   │   ├── bottom_nav_bar.dart            # Floating pill navigation with gradient indicators
│   │   ├── candidate_stepper.dart         # 5-phase recruitment workflow progress tracker
│   │   └── breadcrumbs_bar.dart           # Breadcrumb trail (Candidates > Doctor > Job/Call)
│   └── screens/
│       ├── candidates_screen.dart         # Triage dashboard: stat cards, search & filter chips
│       ├── doctor_workspace_screen.dart   # Profile hero, 4 tabs (Overview, Jobs, Apps, History)
│       ├── job_details_screen.dart        # Consent checkbox, simulate apply/request, comments
│       ├── call_workspace_screen.dart     # 5-point talking points checklist, notes scratchpad
│       ├── tasks_screen.dart              # Task checklist with modal sheet task creator
│       ├── calls_queue_screen.dart        # Non-DNC priority call queue
│       └── workflow_guide_screen.dart     # 5-phase interactive workflow architecture
└── test/
    └── app_state_test.dart                # Unit tests for Dart state & workflows
```

---

## 🏗️ Architecture Overview

The project is structured as a **Hybrid Native Android Shell + Reactive Web Client** that can run both as a standalone web application and as a native Android APK:

```
zerotonin_candidate/
├── src/                                  # Web SPA Client Layer
│   ├── index.html                        # App container shell & viewport config
│   ├── app.js                            # Business logic, state machine & workflows
│   └── style.css                         # Mobile-first responsive styling & safe area insets
├── android/                              # Native Android Host Layer (com.ansal.agent)
│   ├── settings.gradle                   # Gradle settings
│   ├── build.gradle                      # Top-level Gradle build configuration
│   ├── gradle.properties                 # JVM arguments & AndroidX flags
│   └── app/
│       ├── build.gradle                  # App-level build config (minSdk 26, targetSdk 35)
│       └── src/main/
│           ├── AndroidManifest.xml       # Native permissions, themes & MainActivity
│           ├── java/com/ansal/agent/
│           │   └── MainActivity.java     # WebView setup, asset interception & hardware back bridge
│           ├── res/
│           │   ├── drawable/ic_launcher.xml  # ANSAL vector icon
│           │   └── values/styles.xml     # AppTheme definition
│           └── assets/                   # Bundled web assets (index.html, app.js, style.css)
├── scripts/
│   └── sync-assets.js                   # One-click script to sync src/ into android assets
├── test/
│   └── app.test.js                       # Comprehensive automated unit & regression test suite
├── dev-server.js                         # Zero-dependency local Node.js development server
├── package.json                          # NPM scripts and project metadata
└── README.md
```

---

## ⚡ Quick Start

### 1. Run in Browser (Local Web Development)
Requires Node.js (v18+). No external dependencies needed:

```bash
# Start the local development server (http://localhost:3000)
npm run dev
# or
npm start
```

### 2. Run Automated Test Suite
Run the built-in Node.js test runner verifying data integrity, filters, talking points, consent gating, and back-stack handling:

```bash
npm test
```

### 3. Sync Web Assets to Android
Whenever you update code in `src/`, copy changes into the Android app assets:

```bash
npm run sync-assets
```

### 4. Build Android APK
Open the `android/` directory in **Android Studio**, or run from command line:

```bash
cd android
./gradlew assembleDebug
```
The compiled APK will be generated at:
`android/app/build/outputs/apk/debug/app-debug.apk`

---

## 📋 End-to-End Workflows

### 1. Doctor Candidate Discovery & Slicing
* **Filters**: Slices candidates by `All`, `Mine` (owned by user), `Unclaimed`, `Follow-up due`, or `Never called`.
* **Search**: Real-time cross-filtering across doctor names, specialties, and cities.
* **Specialty Selector**: Dropdown to isolate specific disciplines (General Medicine, Cardiology, Paediatrics, Radiology, Anaesthesiology).

### 2. Doctor Workspace & Hospital Vacancy Matching
* **Doctor Profile**: Intent, total experience, preferred locations, and ownership state.
* **Kerala District Filter**: Filter hospital vacancies across 14 Kerala districts (Ernakulam/Kochi, Thrissur, Kottayam, Kozhikode, Kannur, etc.) with real-time vacancy counters.
* **Match Score**: Dynamic percentage relevance calculation against the doctor's specialty.

### 3. Consent-Gated Placement Actions
* **Consent Enforced**: Recruiter must explicitly check *"The doctor agreed to this action"* before submitting.
* **Simulate Apply on Behalf**: Associates the candidate to the vacancy with official stage `NEW` and recruiter stage `Applied`.
* **Simulate Request Details**: Exclusive to `✦ ELITE` vacancies; marks candidate as `Interested`.
* **Tracking Stages**: Permitted progression (`Interview scheduled` $\rightarrow$ `Offer made` $\rightarrow$ `Joined` or `Application Withdrawn`).

### 4. Guided Call Workspace & Script Compliance
* **5-Point Talking Points Checklist**:
  1. *Is this a convenient time to speak?*
  2. *Confirm current role and availability*
  3. *Discuss preferred location and work schedule*
  4. *Review relevant vacancies and applications*
  5. *Agree on the next step and follow-up*
* **Call Note Preserved**: Draft notes remain intact even when switching to Jobs or Applications tabs during the call.
* **Auto-Claim Ownership**: Interacting with an `Unclaimed` candidate automatically claims the candidate to `You`.
* **Follow-up Scheduling**: Selecting `Call back later` enforces future IST datetime selection and automatically creates a linked Task and Outreach item.

### 5. DNC (Do Not Call) Safety Guard
* Selecting `Do not call` immediately flags the doctor with `dnc: true`, disables call preparation, blocks placement submissions, and resolves open follow-ups.

### 6. Android Hardware Back Button Bridge
* `MainActivity.java` intercepts Android's physical back button via `onBackPressed()`, dispatching to `window.ansalAndroidBack()`:
  * Closes Job Details if open $\rightarrow$ returns `true`
  * Closes Call Workspace if open $\rightarrow$ returns `true`
  * Closes Candidate Workspace if open $\rightarrow$ returns `true`
  * Returns to Candidates root from Tasks/Calls $\rightarrow$ returns `true`
  * If already at root $\rightarrow$ displays a native Android exit confirmation dialog (*"Close ANSAL Agent?"*).
