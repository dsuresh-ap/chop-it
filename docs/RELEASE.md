# App Store release

Checked December 27, 2026 against Apple's pages. This is research, not legal advice.
The listing text is in [store/listing.md](../store/listing.md), the pictures in `store/screenshots`.

## Legal and policy
| Topic | State |
|---|---|
| Kids category ([guideline 1.3](https://developer.apple.com/app-store/review/guidelines/)) | No purchases, ads, analytics or third-party code. The only links are in the parents' corner, behind a gate. |
| Privacy policy (5.1.1, 5.1.4) | In the app, in the parents' corner, and in `PRIVACY.md`. Change both together. |
| Children's privacy laws (such as COPPA and GDPR) | The app sends nothing anywhere, so nobody receives a child's data. Look again before adding networking or any SDK. |
| Privacy manifest | `PrivacyInfo.xcprivacy`: no tracking, no data, `UserDefaults` for the app's own settings. |
| Encryption | None. Answered in `Info.plist` (`ITSAppUsesNonExemptEncryption`), so no question at upload. |
| Art, music and sounds | Original, made in code. No fonts, photos or samples from others. |
| Contact (1.5) | apps@dhananjaysuresh.com, in the app and in `SUPPORT.md`. Send it a test message before submitting. |
| Age-signal laws | See below. Worth a lawyer's time. |
| The name | See below. Your decision. |

**Age-signal laws.** From January 1, 2027, California's Digital Age Assurance Act has app developers ask for an age signal when
an app is downloaded or launched, according to the legislature's
[analysis of AB 1856](https://billtexts.s3.amazonaws.com/ca/ca-analysishttps-leginfo-legislature-ca-gov-faces-billAnalysisClient-xhtml-bill-id-202520260AB1856-ca-analysis-405548.pdf).
The same bill stops anyone asking who does not have to. We found no exemption for small, free or offline apps, but have not
read the final text of the law. Texas ([SB 2420](https://capitol.texas.gov/tlodocs/89R/billtext/html/SB02420F.htm)) has a similar duty,
in force while a court case continues.
So `AgeSignal.swift` asks at launch only where iOS says the law requires it, and throws the answer away. Ask a lawyer:
- Is throwing the answer away enough, in California and in Texas?
- Does a bigger update need the parents' consent first? Apple's overview: [age assurance](https://developer.apple.com/support/age-assurance/).

**The name.** We found no app called exactly "Chop It" in the US store, but two games are called "Chop It Up". CHOPIT is a registered US
trademark for kitchen knives and chopping boards (serial 79430646), and CHOP CHOP is reported as registered for computer games
(serial 85295158). Neither is the same mark for the same goods, but the first is close to what this game shows. Search
[USPTO](https://tmsearch.uspto.gov) yourself, and ask a lawyer if the name matters to you. App Store Connect only confirms that a name is free
when the app is created.

## 1. Before uploading
1. Merge to `main`, then open the support and privacy links from the listing while signed out of GitHub.
2. In App Store Connect, under Business, check that the free apps agreement is active and answer the EU trader question.
   A free hobby app with no income is often not a trader, but Apple leaves that judgement to you. A trader's address, phone and email are shown in the EU.
3. In Xcode, open the target's Signing & Capabilities once. Xcode registers `com.dhananjaysuresh.chopit` and its
   Declared Age Range capability.

## 2. Create the app
My Apps, +, New App. This cannot be done with the API key.

| Field | Value |
|---|---|
| Platform | iOS |
| Name | from the listing |
| Language | English (U.S.) |
| Bundle ID | `com.dhananjaysuresh.chopit` |
| SKU | `chopit-ios` |

## 3. Upload the build
The issuer ID is above the key list in App Store Connect, under Users and Access, Integrations. The key needs the Admin role, or App Manager
with access to cloud signing.

```bash
ASC_KEY_ID=... ASC_ISSUER_ID=... tools/upload.sh
```

It archives, signs and uploads, and does not submit anything. Without the key, use Xcode instead: Product, Archive, Distribute App.
The build appears under TestFlight after processing. For a later upload raise `MARKETING_VERSION`; Xcode raises the build number itself.

## 4. Fill in App Store Connect
1. **App information:** subtitle, privacy policy URL. Category Games, with Family and Simulation.
2. **Age rating:** answer No or None to everything, including the questions added in November 2026. The result should be 4+.
   - Parental Controls: we suggest No. The sleep time and difficulty are preferences, and difficulty can be changed outside the gate.
   - Age Assurance: No. The app never limits anything by age.
   - Then choose **Made for Kids, 5 and under. This cannot be undone after approval**, and every later update must follow the Kids rules.
3. **App privacy:** "No, we do not collect data from this app".
4. **Pricing and availability:** price 0.
   - Leave out **China mainland** and **Vietnam**: games need a government licence there.
   - Turn off Apple Vision Pro (Made for Kids is not offered there) and Mac (not tested).
5. **Version page:** screenshots, promotional text, description, keywords, support URL, copyright, review notes and your contact details.
   Turn off "Sign-in required".

## 5. Test, then submit
- [ ] Install from TestFlight on a real iPad and iPhone. Play one meal, check the sound, the silent switch and the parents' corner.
- [ ] On a real device: swipe up once from the bottom edge. The home bar may appear, but the game must stay open.
- [ ] Turn on airplane mode and play a meal.
- [ ] If you can, test the age question with a sandbox Apple Account set to a region that requires it. Simulators never showed it.
- [ ] Choose the build, choose "Manually release this version", then Add for Review.

## Before every release
- Run the tests, and play every meal at every level by tapping only: `-recipe <name> -difficulty <level> -autoplay YES -speed 4`.
- If the privacy text changes, change `PRIVACY.md` and `PrivacyText.swift` together, with a new date.
- Apps built with the iOS 27.1 SDK or later need iPhone Duo screenshots from April 2027. They are in `store/screenshots/iphone-duo-*`.
  Layout checked in the iPhone Duo simulator (iOS 27.1) on December 27, 2026, closed, half open and open. Not yet on a real one.
  Release build 1.0 (2) or later: build 1 lacks the fix for the closed screen, where the home button covered an order in the rush.
