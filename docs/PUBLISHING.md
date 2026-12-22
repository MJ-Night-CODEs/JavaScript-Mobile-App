# Publishing and earning: checklist

The app already includes ads, a "Remove ads" purchase, ratings, in-app
updates, sharing and a "More apps" link. Most of them run on **placeholders**
until you connect your own Google Play and AdMob accounts. Work through this
list before the first release.

## 1. Decide the package name (permanent)

`com.jslab.firstprinciples.js_first_principles_dom_lab` is the application id
(see `android/app/build.gradle.kts` and `AppMetadata.packageName`). Google
Play never lets you change it after the first upload. If you want a shorter id
such as `com.yourname.jslab`, change `applicationId`, `namespace`, the Kotlin
package folder and `AppMetadata.packageName` **before** uploading.

## 2. Upload key (signing)

Release builds are signed with the debug key until you create a real one:

```sh
keytool -genkey -v -keystore ~/jslab-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then create `android/key.properties` (it is git-ignored; never commit it):

```properties
storePassword=…
keyPassword=…
keyAlias=upload
storeFile=/home/you/jslab-upload.jks
```

`build.gradle.kts` picks it up automatically. Back the keystore up somewhere
safe. Enrol in **Play App Signing** when you create the app.

Build the bundle Google Play wants:

```sh
flutter build appbundle --release
```

## 3. AdMob (ads income)

1. Create an account at admob.google.com and add an Android app.
2. Create two ad units: an **anchored adaptive banner** and an
   **interstitial**.
3. Replace the test ids:
   - App id: `android/app/src/main/AndroidManifest.xml`,
     `com.google.android.gms.ads.APPLICATION_ID` (looks like
     `ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`).
   - Ad unit ids: `lib/features/monetization/domain/monetization_config.dart`
     (`bannerAdUnitId`, `interstitialAdUnitId`).
4. In AdMob → Privacy & messaging, create a **GDPR consent message** (needed
   for the EEA and UK) and, optionally, a US state regulations message. The app
   already shows these through Google's UMP SDK and adds an "Ad privacy
   choices" button in About & Privacy when it is required.
5. Add `app-ads.txt` to a website you list as the developer site on Google
   Play (AdMob shows the exact line).

Never tap your own real ads. While testing with real ids, add your phone as a
test device in AdMob, or keep the test ids until the release build.

Where ads appear (by design, to keep learning pleasant):

- A small banner at the bottom of Dashboard, Curriculum, Quiz, Q&A and
  Programs. It never appears in lessons, the JS Compiler or Settings.
- A full-screen ad only after a finished quiz, at most every 2nd quiz and
  never twice within 4 minutes (`MonetizationConfig`).
- Ad content is limited to the **T (teen)** rating.

## 4. "Remove ads" purchase (Google Play Billing)

1. In the Play Console, set up a payments profile (merchant account).
2. Upload a build that includes billing (any build of this app) to the
   internal testing track first; products can only be created after that.
3. Monetize → Products → **One-time products** → create a product with id
   **`remove_ads`** (or change `MonetizationConfig.removeAdsProductId`), set a
   price (for example the equivalent of US$2.99) and activate it.
4. Add your Google account under Settings → **License testing** to buy without
   being charged.

The app acknowledges purchases (otherwise Google refunds them after three
days), remembers Pro on the device, and restores it automatically after a
reinstall or on a new phone. "Restore purchase" is also on the Remove ads
screen.

At each start, if Pro is cached, the app asks Google Play whether the account
still owns `remove_ads`. When Play clearly answers "no" (refunded, revoked or
a different account), ads come back; when Play cannot be reached, Pro is kept.
Purchases are checked on the phone only. Someone with a rooted phone and a
patched app could still unlock Pro without paying. Stopping that needs a
server that verifies purchase tokens with the Google Play Developer API,
which is only worth it if the product earns a lot.

## 5. Rating, updates and "More apps"

- **Rate the app** opens the Play listing. The in-app review card from Google
  appears automatically after a learner scores 80% or more, at most once every
  60 days. Google also limits how often it shows.
- **Check for updates** uses Google Play in-app updates. It only works when
  the app was installed from Google Play; otherwise it offers to open the
  listing.
- **More apps** searches Google Play for `pub:<developer name>`. Set
  `AppMetadata.playDeveloperName` to your developer name **exactly** as it
  appears in the Play Console.

- **Send feedback** opens the learner's email app with a message addressed
  to `AppMetadata.supportEmail` (`lib/core/app_metadata.dart`), currently
  onight252@gmail.com. The body starts with the category and the date and
  time sent; app and Android versions follow if the learner leaves that
  option on. The learner presses Send in their email app, so it arrives
  from their own address and a reply goes straight back to them. There is
  no share-sheet fallback: with no email app, the screen says so, keeps the
  message and offers to copy it. Learners and the Play listing see this
  address; use the same one as the Play listing's contact email.

## 6. Store listing and policy forms

- **Privacy policy URL** (required because of ads and purchases). Host a page,
  for example on GitHub Pages or Google Sites, based on the in-app summary in
  About & Privacy. Say that the app uses Google AdMob (advertising ID,
  approximate location, device info, consent) and Google Play Billing, and
  that learning data stays on the device.
- **Data safety form**: data is not collected by the app itself. The AdMob SDK
  collects the device or other IDs, approximate location and app interactions
  for advertising and fraud prevention. Purchase history is handled by Google
  Play. Data is encrypted in transit. Learners cannot request deletion of what
  they never send to you; local data is removed on uninstall.
- **Ads declaration**: "Yes, my app contains ads".
- **Target audience**: choose 13+ (or 16+/18+). If you include children under
  13, the Families policy applies and the ad setup must change
  (child-directed treatment and certified ad networks only).
- **Content rating questionnaire**: education app, no violence, no user
  content sharing, ads present.
- Category: **Education**. Suggested short description: "Learn JavaScript
  offline: lessons, quizzes, 35 programs and a real JS compiler."

## 7. Release checklist

- [ ] Package name final
- [ ] `key.properties` and an upload keystore (backed up)
- [ ] AdMob app id and both ad unit ids replaced
- [ ] GDPR consent message published in AdMob
- [ ] `remove_ads` product active in the Play Console
- [ ] `playDeveloperName` matches your Play developer name
- [x] `supportEmail` set (onight252@gmail.com)
- [ ] Privacy policy hosted and linked in the listing
- [ ] Data safety, ads declaration, target audience and content rating done
- [ ] Bump `version:` in `pubspec.yaml` for every upload
- [ ] Test on the internal testing track: buy (as a license tester), restore,
      ads with consent, rating and the update check
- [ ] Test a refund: buy as a license tester, refund it in the Play Console
      (Order management), restart the app: ads should come back
- [ ] Build with the upload key: never upload a debug-signed APK or bundle
