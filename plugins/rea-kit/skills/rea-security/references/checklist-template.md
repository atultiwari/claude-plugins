<!-- Template used by rea-security. Replace {{RESEARCHER}} with the researcher's name and pre-fill suggested answers for the app before sending. -->

# Permission and scope checklist for Android app security research

**Version 1.0 · December 2026**

**From:** {{RESEARCHER}} (independent security researcher), the **Researcher**
**To:** the company that owns the app, the **Company**

## Why I am sending this

I would like to study your Android app's security: how it can be taken apart, how its protections work, how
people get around them, and how your servers respond. Some of this work is illegal without the owner's
permission. In India that includes the IT Act 2000 (s. 43 and s. 66, unauthorised access) and the Copyright Act
1957 (s. 65A, getting around technical protection measures, which allows security testing done with the owner's
authorisation). The Digital Personal Data Protection Act 2023 also applies if personal data is involved.

Please go through the list below and mark each item **Yes**, **No**, or **Yes, with conditions**. Anything you
leave blank counts as **No**. A short reply email from a person with authority that says "approved as marked" and
attaches this file is enough. You do not need a formal contract unless you want one.

I keep a copy of this signed checklist and check every action against it. If I want to do something it does not
cover, I stop and ask you first.

> **How to fill it in:** in each table, put one mark in the **Yes**, **No** or **Conditions** column. Write any
> condition (a limit, a time window, a host) in the last column. Items marked ★ are the ones that most often
> cause disputes later. Please decide those explicitly.

---

## Part A: Who, what, when

### A1. Parties and authority

| # | Item | Answer |
|---|---|---|
| A1.1 | Company's legal name and registration number (for an Indian company, the CIN) | |
| A1.2 | Name, role and email of the person signing. This should be a director, the CISO, head of security, or legal counsel: someone who can authorise testing of the Company's systems | |
| A1.3 | Confirm the Company owns the app, its servers and its content, or is entitled to authorise testing of them. List any parts that belong to third parties, such as a hosting, video-delivery or payment provider whose own terms apply | |
| A1.4 | Contact for urgent stops: name, phone and email, reachable during the test window | |
| A1.5 | Who on the Company side may see findings before they are fixed | |
| A1.6 | Does this permission sit under an existing programme (bug bounty, VDP)? Give its name and URL. If this checklist and the programme rules conflict, which one wins? | |
| A1.7 | Researcher's identity as known to the Company: name, email, test account IDs, device fingerprints and source IP addresses (see A3) | |

### A2. App, versions and time window

| # | Item | Answer |
|---|---|---|
| A2.1 | App name(s) and Android package name(s) in scope | |
| A2.2 | Versions in scope: current Play Store release, betas, older versions | |
| A2.3 | Other clients in scope (website, iOS app, smart-TV app, desktop app), or Android only | |
| A2.4 | Start date, end date, and any blackout times (exam days, live classes, releases) | |
| A2.5 | May the permission be extended by email for follow-up checks after a fix? | |

### A3. How the Researcher will identify their traffic

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| A3.1 | The Researcher adds a fixed header to every request they make by hand or with scripts, for example `X-Research: <agreed tag>` | | | |
| A3.2 | The Researcher tells the Company their public IP address(es) before active testing, so the Company can tell the Researcher's traffic apart and allow-list it if it wants | | | |

### A4. Use of AI assistants ★

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| A4.1 | The Researcher may use an AI coding assistant (Anthropic's Claude) to help analyse the app. Decompiled code, app resources, network logs and notes are then processed by that cloud service under its commercial terms | | | |
| A4.2 | The AI assistant runs under fixed rules: it never types passwords or one-time codes, never makes purchases, never contacts the Company's users, and masks any secrets it finds | | | |

---

## Part B: Static analysis (taking the app file apart, no running app)

This happens offline on the Researcher's own computer, so the risk to the Company is low.

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| B1 | Download the app from Google Play onto the Researcher's own test device and copy the app files (APK / split APKs) off it | | | |
| B2 | Unpack the app and read its manifest, resources, assets and bundled files | | | |
| B3 | Decompile Java/Kotlin bytecode (DEX) into readable code | | | |
| B4 | Decompile JavaScript or Hermes bytecode (React Native apps) | | | |
| B5 | Analyse Flutter/Dart AOT snapshots | | | |
| B6 | Disassemble and decompile native libraries (`.so` files), including the Company's own anti-tamper or DRM-related code | | | |
| B7 | Analyse third-party SDKs bundled in the app (analytics, ads, payments, video players, protection SDKs) only as far as they affect the Company's app's security | | | |
| B8 | Keep the decompiled output on the Researcher's encrypted disk until the end of the engagement, then delete it (see Part J) | | | |

---

## Part C: Dynamic analysis on the Researcher's test devices

This means running the app and watching it. It happens on devices the Researcher owns and controls.

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| C1 | Run the app on Android emulators | | | |
| C2 | Run the app on rooted physical test devices owned by the Researcher | | | |
| C3 | Attach runtime instrumentation (Frida or similar) to hook and change the app's functions while it runs | | | |
| C4 | Read and dump the app's memory while it runs, including decrypted data and keys held in memory | | | |
| C5 | Read the app's local storage on the test device (databases, shared preferences, cached and downloaded files) | | | |
| C6 | Intercept the app's own network traffic through a proxy the Researcher controls (man-in-the-middle on the Researcher's device only) | | | |
| C7 ★ | Bypass certificate pinning to do C6 | | | |
| C8 | Bypass or switch off root, emulator, debugger, Frida and hooking detection on the test device | | | |
| C9 | Bypass Google Play Integrity / SafetyNet / licence checks (such as pairip) **on the test device only**, in memory or in a local copy | | | |
| C10 | Use screen capture or recording on the test device, including getting around the app's screenshot blocking (`FLAG_SECURE`) | | | |

---

## Part D: Modified copies of the app

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| D1 | Patch the app file (smali, native or resource changes) to remove or weaken protections, for testing | | | |
| D2 | Re-sign patched copies with the Researcher's own key and install them on test devices | | | |
| D3 | Build small proof-of-concept tools or scripts that show a weakness, handed to the Company only | | | |

**Fixed rule (not optional):** modified copies of the app, patching scripts and proof-of-concept tools are
**never** shared, published, uploaded or given to anyone other than the Company's named contacts. They live only on
the Researcher's test devices and encrypted disk, and are deleted as Part J says. Proof-of-concept code that the
Company receives must not work as a ready-made piracy tool: it shows the weakness and stops there.

---

## Part E: Server-side testing ★

This is the part where testing can affect real systems, so every host must be listed.

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| E1 | Hosts and APIs in scope (list them, for example `api.example.com`, `*.example.com`). Anything not listed is out of scope | | | |
| E2 | Is there a staging or test environment the Researcher should use instead of production? (host names) | | | |
| E3 | Hosts that are explicitly **out of scope**: third-party CDNs, payment gateways, email/SMS providers, video-DRM licence servers run by others | | | |
| E4 | Replay and modify the app's own API calls with the Researcher's own test accounts and tokens | | | |
| E5 | Test authentication and session handling: token lifetime, refresh, logout, device binding, simultaneous logins | | | |
| E6 | Test authorisation between the Researcher's **own** two or more test accounts (can account A see or change B's data?) | | | |
| E7 | Test whether paid content or features can be fetched by a free or lower-plan account through the API | | | |
| E8 | Test rate limits and abuse controls at low volume. Maximum request rate (for example 5 requests per second) and when | | | |
| E9 | Automated scanners (Burp active scan, nuclei, ffuf). Which hosts, what rate | | | |
| E10 | Check for exposed cloud storage, misconfigured buckets and open endpoints belonging to the Company | | | |

**Fixed rules (not optional):**
- No denial of service, load testing or flooding, and no testing that could slow the service for real users.
- No changing, deleting or creating data belonging to any real user. Write tests only on the Researcher's test
  accounts.
- No social engineering, phishing or physical attempts on staff, faculty or users.
- No attempts on the Company's internal network, staff accounts, source repositories or cloud consoles, unless
  listed in E1.
- If a test starts to cause errors or slowness, the Researcher stops at once and tells the A1.4 contact.

---

## Part F: Payments and plan entitlement

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| F1 | The Company provides test accounts that already have the paid plan(s), so no real purchase is needed | | | |
| F2 | The Researcher may make real purchases with their own money, with a refund or reimbursement agreed in advance (amount, plan) | | | |
| F3 ★ | The Researcher may **fake** a paid plan locally (in memory or in a patched copy on the test device), to see what the app trusts | | | |
| F4 | While a fake plan is active, the app's network traffic is blocked or routed to a local stub, so no fake entitlement or fake receipt reaches the Company's or Google's servers | | | |
| F5 | Test the server's receipt and purchase verification with **made-up** receipts sent from a test account (this does reach the server) | | | |
| F6 | Test coupon, referral, trial and promo-code logic with test accounts (state any limits) | | | |

**Fixed rules (not optional):** no real payment instruments of anyone else, no chargebacks, no attacks on the
payment provider itself, and anything gained by mistake (credit, plan time) is reported and given back.

---

## Part G: Content protection and DRM ★

For apps that sell video, audio, PDFs or question banks. Please decide each item carefully: these are the
questions that lead to disputes later if left vague.

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| G1 | Study how content is protected: encryption, Widevine or other DRM, offline-download storage, watermarking, licence and key requests | | | |
| G2 | Find and test the Company's **own** protection layers: its API that hands out content URLs or keys, its encryption of offline downloads, its checks on device, root or screen recording | | | |
| G3 | Record which Widevine security level the app accepts (L1 hardware-backed, L3 software) and whether content plays on L3, rooted or emulated devices | | | |
| G4 | Attack Widevine itself (the Google CDM, keybox or device keys). **Recommended answer: No.** It belongs to Google, not to the Company, and is not needed to find weaknesses in the Company's own setup | | | |
| G5 ★ | Download protected content as **proof** that a bypass works | | | |
| G6 ★ | How much may be downloaded as proof: one video? Only the first N minutes? One PDF? (state a limit) | | | |
| G7 ★ | Where proof copies are kept: an encrypted folder on the Researcher's machine, never in cloud sync, never on a shared drive | | | |
| G8 ★ | How proof copies are handed over: a file hash and a short screen recording are enough; the full file is sent only if the Company asks | | | |
| G9 ★ | When proof copies are deleted: within N days of the Company confirming the finding, or at the end of the engagement, whichever is first. The Researcher confirms deletion in writing | | | |
| G10 | Investigate how piracy happens in the wild: look at public piracy channels, sites and groups, and describe the tools and methods they use | | | |
| G11 | During G10, the Researcher may download and run **piracy tools** in an isolated machine to see how they work. **Recommended answer: only with conditions** (isolated VM, never on a machine with personal data) | | | |
| G12 | During G10, the Researcher must **not** download pirated copies of the Company's content, buy from pirates, or join paid piracy groups. **Recommended answer: confirm this rule** | | | |
| G13 | Test whether watermarks (visible or forensic) survive download and re-encoding, and whether they identify the account | | | |

**Fixed rules (not optional):** proof copies are kept only as evidence and are never watched for study,
shared, uploaded, sold or kept after G9's deadline.

---

## Part H: Accounts and logins

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| H1 | The Company creates test accounts for the Researcher (number of accounts, plans) | | | |
| H2 | The Researcher may create their own test accounts (how many, with which email domain or phone numbers) | | | |
| H3 | Test accounts may be used on several devices at once, and device limits may be tested on them | | | |
| H4 | Test accounts may be locked, banned or flagged by the Company's systems during testing, and the Company will reset them | | | |
| H5 | The Company's Terms of Service clauses that forbid reverse engineering, recording, rooted devices or modified apps are **waived for these test accounts and test devices**, for the length of the engagement | | | |
| H6 | The Company will not take action (account ban, legal notice, complaint) against the Researcher for activity within this checklist | | | |

**Fixed rule:** the Researcher types all passwords and one-time codes themselves. The AI assistant never sees
or types them. The Researcher never uses or attempts to use anyone else's account.

---

## Part I: Personal data and stop rules

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| I1 | Name of the Company's Data Protection Officer or grievance officer under the DPDP Act, for reports that involve personal data | | | |
| I2 | When the Researcher must prove access to other users' data, they may view **one** record (or the smallest amount needed), take a redacted screenshot, and stop | | | |
| I3 | The Researcher may **not** download, keep, list or count other users' personal data beyond I2 | | | |

**Fixed rule (stop and report):** if the Researcher reaches any real user's personal data (name, phone, email,
payment details, exam scores, health or other sensitive data), they stop that line of testing, tell the A1.4
contact within 24 hours, keep only the minimum redacted proof, and delete anything else at once. The Company
decides whether it has a duty to notify the Data Protection Board of India, users or CERT-In. The Researcher does
not notify anyone without the Company's agreement, unless the law requires it.

---

## Part J: Secrets, evidence and deletion

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| J1 | Secrets found in the app or traffic (API keys, tokens, signing keys, cloud credentials) are reported **masked**: only the first 4 and last 4 characters are shown, for example `AIza…k9Qz` | | | |
| J2 | The Researcher may check whether a found secret works with **one** harmless, read-only request, then stops. **Recommended answer: Yes, read-only, one request** | | | |
| J3 | The Researcher must **not** use found secrets to reach other systems, read data or change anything | | | |
| J4 | How long evidence (captures, logs, decompiled code, screenshots) is kept after the final report: for example 90 days, then deleted | | | |
| J5 | The Researcher confirms deletion in writing at the end | | | |

---

## Part K: Reporting and disclosure

| # | Item | Answer |
|---|---|---|
| K1 | Where reports go (email, form, platform), and whether they must be encrypted | |
| K2 | Report format: each finding with title, severity (CVSS 4.0 or the Company's scale), affected versions or hosts, steps to reproduce, tools used, proof, impact, and suggested fix. A plain-language summary for management. Accepted, or does the Company want a different format? | |
| K3 | Timelines: Company acknowledges within ___ working days, gives a severity view within ___, aims to fix within ___ days (90 is common) | |
| K4 | Coordinated disclosure: may the Researcher publish a write-up after the fix? When (for example 30 days after fix), and with Company review of the text? Or never? | |
| K5 | Credit: may the Researcher be named in a hall of fame or release notes? May the Researcher mention the engagement on a CV or profile? | |
| K6 | Rewards: bounty amounts or ranges, how duplicates are handled, payment method and time, and taxes | |
| K7 | Confidentiality: what the Researcher must keep secret, and for how long. Does the Company want a separate NDA? | |

---

## Part L: Rebuilds and ownership

| # | Item | Yes | No | Conditions |
|---|---|:-:|:-:|---|
| L1 | Ownership of findings: the Researcher gives the Company a free, permanent licence to use the findings and reports to fix its products. The Researcher keeps their own general methods, tools and know-how | | | |
| L2 | The Researcher may reuse **general** lessons (techniques, not the Company's code or content) in future work for others, without naming the Company | | | |
| L3 | Clean-room rebuild: may the Researcher write a new, independent implementation of any feature after studying the app? **Default: No**, unless agreed separately in writing | | | |
| L4 | The Researcher will not use the Company's content (videos, notes, questions) to train AI models or for any purpose other than this engagement | | | |

---

## Part M: Signatures

By marking and signing, the Company authorises the Researcher to carry out the items marked **Yes** or **Yes,
with conditions**, within the time window in A2, on the systems in A2 and E1, and agrees not to take legal or
account action against good-faith activity within that scope. The Researcher agrees to stay within the marked
scope, to follow every **fixed rule** above, and to stop and ask when in doubt.

| | Company | Researcher |
|---|---|---|
| Name | | {{RESEARCHER}} |
| Role | | Independent security researcher |
| Signature or approving email | | |
| Date | | |

*This checklist is a practical template, not legal advice. For high-value engagements, both sides may wish to
have it reviewed by a lawyer.*
