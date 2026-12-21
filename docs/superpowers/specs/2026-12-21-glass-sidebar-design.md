# Glass sidebar design

Approved by the developer on 2026-12-21 (option A).

## Intent
Make the side menu look and move like the "Frosted glass sidebar UI" reference
video, so the app feels premium before it is published. Then test on several
screen sizes, not only the Pixel 3a.

## Approaches
- **A (chosen):** icon bar only on wide screens (600dp and up). On phones the
  menu button opens the full glass panel, so lessons and the code editor keep
  the full width.
- B: icon bar on every screen. Closest to the video, but takes about 60 of
  393dp on a Pixel 3a.

## What gets built
- Floating rounded panel that blurs what is behind it. Raspberry brand color,
  not the video's lime. Text stays readable (4.5:1) in light and dark.
- Header (logo, name, PRO badge), round close/collapse button, lesson search.
- LEARN: Dashboard, Curriculum (count badge, folds open to the available
  levels; tapping a level opens it), JS Compiler.
- PRACTICE: Quiz, Q&A, Programs.
- "Support the app" slides to a second page with a back arrow: Remove ads /
  JS Lab Pro, Rate, Send feedback, Share, More apps, Check for updates.
- Settings, About & Privacy, Replay Onboarding, Night mode switch, and a
  footer with streak, lessons, mastery and the offline note.
- The selection pill glides between rows; rows respond to touch.
- Wide screens: a glass icon bar with tooltips that stretches into the panel.
  It must not cover page content or ads while collapsed.

## Rules
- Every current menu item stays reachable.
- Night mode sets Light or Dark. Following the system stays in Settings.
- Motion is skipped when Android's "remove animations" is on.
- Touch targets are at least 48dp; everything has a screen reader label.
- System Back: second page -> menu -> closed -> Dashboard -> exit.
- No new packages. Learning data and settings formats do not change.

## Testing
Widget tests, then emulators: small phone, normal phone, tablet, portrait and
landscape, plus one older Android version. The personal Pixel 3a is only used
for a final smoothness check when the developer says it is free.

## Left to the builder
Exact sizes, blur strength, durations and curves; file layout.
