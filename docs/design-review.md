# Airloom design and flow review

The lesson asks one question. Can someone identify the highest reading using sight, sound or touch? The first screen offers a guided lesson and a direct route to practice. Both lead to the same timeline and challenge.

## Airloom 3.0 implementation audit

The [Figma flows](https://www.figma.com/design/R1c83Bihlhl95LQtoNkG5x/Airloom?node-id=50-2) share one responsive SwiftUI page. Start opens the timeline. Rebuild, the second day and comparison follow. Explore retains the guided introduction, first-day quiz, city comparison and particle lab. The sidebar can open the comparison directly as a reveal. Back and Home stop playback.

The initial selection remains dawn so Play covers all four readings. The Figma timeline illustrates the selected afternoon state. Native navigation, system fonts, extra text labels, Previous and Next support assistive technology and keyboard use. Two final charts share the timeline scale and use the actual second-day order. The guide includes sound, pace, hardware-dependent haptics and reset.

The model uses six hand-authored contours. A tie withholds the shape label. Independent corrections still apply. Regression checks cover the tie, the placement of the new peak and the mapping from time to audio. No model accuracy, real-world air quality or user outcome is inferred.

A 320-point preview exposed a wrapped time beside four pulse dots. The new layout keeps the time intact and falls back to the note when space runs out. Content previews include 402 × 874, 1024 × 834 and 1440 × 900 plus accessibility-size layout and dark appearance. These are macOS renders. They exclude the native navigation stack and do not validate iOS sizing, VoiceOver announcements, actual hardware or playback timing. Full Xcode build, device checks below and a timed user trial remain release gates.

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
| Accessibility | Dark appearance was forced. Large text competed with the chart and short rows. | The welcome and sensory guide use the dark skyline palette. Other screens follow system appearance. At accessibility sizes the chart becomes a list, columns stack and pickers use menus. |

## Design references

Apple’s [Materials](https://developer.apple.com/design/human-interface-guidelines/materials) and [design system session](https://developer.apple.com/videos/play/wwdc2025/356/) informed the use of native navigation and toolbar controls. The Airloom wordmark switches between dawn and dusk. The chart stays on a solid surface. [Charting data](https://developer.apple.com/design/human-interface-guidelines/charting-data) and [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) informed the adjustable chart, text alternatives and redundant selection cues.

The four visual references informed different decisions. [Govin](https://x.com/goan999999/status/2136487249760100747) pointed to platform guidelines. [Lutz](https://x.com/lutzvis/status/2136900753251774766) prompted a palette drawn from the skyline. [Jidan](https://x.com/jahidul47426/status/2137252267594276867) informed alignment and consistent gutters. [Gokhan](https://x.com/gkurttech/status/2137800281685471526) informed the single visual focus and shorter labels. The artwork comes from Airloom’s existing asset catalog.

## Verification

The command-line checks cover model behavior, audio decoding and macOS compilation. Offscreen macOS SwiftUI previews were inspected at narrow and wide widths, in light and dark appearances. These previews cover content layout only.

Before a device demo, check the following in Xcode and on hardware.

- Run the guided path on iPhone and iPad. Check the Back gesture, house button and toolbar, including after changing cues during playback.
- With VoiceOver, adjust the chart, retry an incorrect answer and finish the lesson with sound off. Repeat at the largest Dynamic Type size.
- On a supported iPhone, compare the single pulse at dawn with four at the peak. Pause playback and background the app to check cancellation.
- Turn on Reduce Motion in the lab. Confirm that particles stop and that changing density still works. Resize the iPad window while comparing two cities.

## 2027 submission review

**Main opportunity.** Finding 14:00 after seeing the graph can test recall of a time. Rebuilding the entire contour requires the learner to compare all four cues. The timeline leads to reconstruction and then a second day with a different peak. The original quiz remains available for practice. Keep city comparisons and the particle lab optional because neither teaches the index-to-pitch relationship.

**Proposed three-minute rehearsal.** Spend 60 seconds comparing dawn and afternoon, playing and scrubbing the timeline, 55 seconds rebuilding the day, 35 seconds finding the new peak and 15 seconds comparing the graphs. Leave 15 seconds for a retry. These are targets. Time a first-time user offline before claiming the route fits.

**Visual hierarchy.** The skyline supplies place and time. Motion is confined to the particle experiment. Reconstruction uses the full content column for four native sliders, a secondary playback control and one prominent check action. The quiz has equal-width choices. At XXXL the timeline switches to rows. Mac content previews at 320 and 375 points and a wide split view cannot verify iOS safe areas, toolbar overflow or touch behavior.

**Local logic.** There is no server, database or network dependency. Each window owns its feedback player. Navigation and inactive scenes stop playback. Audio failure leaves text cues available. A solved quiz now clears the result on another preview. Reconstruction compares signed changes in ordinal heights using Manhattan distance to six hand-designed contours. Uniform pitch shifts preserve the features. Ties omit the shape label. This small 1-NN model has no measured generalization accuracy. Exact comparison independently determines completion and correction. Test all 256 inputs with sh Tests/check.sh.

**Before submission, in priority order**

1. Build the shared scheme in Xcode 27 or later, including asset compilation and signing. Test a fresh offline launch from the extracted ZIP. Verify iPhone portrait and landscape, iPad narrow multitasking and Mac keyboard navigation. Interrupt playback with headphones disconnecting and rapid navigation. Verify no delayed pulses and no competing notes.
2. Run the same task with VoiceOver users and with sound disabled. Ask learners to describe the two falls after the peak. Record unaided completion, time, retries and which cue was useful with consent. Check whether they find the second peak without relying on 14:00. The first mismatch sets the new peak unless it was 14:00 or there was no error, in which case the peak moves to 18:00. This is a practice rule independent of the classifier. No user outcomes have been measured yet.
3. Explain from personal experience why Jakarta and nonvisual data access matter. Document a specific change driven by real feedback. Explain why four ranked notes preserve order but lose the magnitude of differences. Keep fictional data labeled. Verify artwork rights and disclose all AI assistance in the submission, including generated assets, code, copy and testing. Be able to explain and modify the implementation independently.

See Apple's [challenge criteria](https://developer.apple.com/swift-student-challenge/), [eligibility](https://developer.apple.com/swift-student-challenge/eligibility/) and [terms](https://developer.apple.com/swift-student-challenge/policy/).
