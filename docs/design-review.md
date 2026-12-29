# Airloom design and flow review

The lesson asks one question. Can someone identify the highest reading using sight, sound or touch? The first screen offers a guided lesson and a direct route to practice. Both lead to the same timeline and challenge.

## What changed

| Area | Finding | Revision |
| --- | --- | --- |
| Home | Settings and help had almost as much visual weight as the lesson. | The skyline anchors the screen. One filled button starts the lesson. The toolbar holds settings and help. |
| Navigation | Custom Back and Home controls scrolled away with the page. | A SwiftUI navigation stack provides Back. The house icon returns to the main menu. Opening another screen pauses playback. |
| Timeline | Equal spacing made the eight hours before 14:00 look as short as the next four. | Time determines both point placement and hit testing. A ring and vertical guide identify the current reading. |
| Playback | The last note automatically opened the review and interrupted inspection. | The final value stays visible. Replay starts at dawn. The user chooses when to review. |
| Challenge | Feedback could appear below the visible area. Revealing the answer looked like solving it. | Feedback appears under the chosen time. A correct answer and a reveal have distinct headings. |
| City comparison | Only the first skyline was visible. | Both skylines share a scale for the bars. The larger value and difference are stated in words. Choosing the other city swaps the pair. |
| Atmosphere Lab | Density was the only control. | Drift can stop, slow down or speed up. Reduce Motion takes precedence. |
| Accessibility | Dark appearance was forced. Large text competed with the chart and short rows. | Content follows system appearance. At accessibility sizes the chart becomes a list, columns stack and pickers use menus. |

## Design references

Apple’s [Materials](https://developer.apple.com/design/human-interface-guidelines/materials) and [design system session](https://developer.apple.com/videos/play/wwdc2025/356/) informed the use of native navigation and toolbar controls. The sky switch uses a standard material over artwork. The chart stays on a solid surface. [Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data) and [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) informed the adjustable chart, text alternatives and redundant selection cues.

The four visual references informed different decisions. [Govin](https://x.com/goan999999/status/2136487249760100747) pointed to platform guidelines. [Lutz](https://x.com/lutzvis/status/2136900753251774766) prompted a palette drawn from the skyline. [Jidan](https://x.com/jahidul47426/status/2137252267594276867) informed alignment and consistent gutters. [Gokhan](https://x.com/gkurttech/status/2137800281685471526) informed the single visual focus and shorter labels. The artwork comes from Airloom’s existing asset catalog.

## Verification

The command-line checks cover model behavior, audio decoding and macOS compilation. Offscreen macOS SwiftUI previews were inspected at narrow and wide widths, in light and dark appearances. These previews cover content layout only.

Before a device demo, check the following in Xcode and on hardware.

- Run the guided path on iPhone and iPad. Check the Back gesture, house button and toolbar, including after changing cues during playback.
- With VoiceOver, adjust the chart, retry an incorrect answer and finish the lesson with sound off. Repeat at the largest Dynamic Type size.
- On a supported iPhone, compare the single pulse at dawn with four at the peak. Pause playback and background the app to check cancellation.
- Turn on Reduce Motion in the lab. Confirm that particles stop and that changing density still works. Resize the iPad window while comparing two cities.
