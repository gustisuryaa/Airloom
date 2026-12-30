# Airloom

Can you hear a graph? Airloom turns four simulated air pollution readings from Jakarta into a short listening exercise. As the index rises, you hear a higher note and feel more pulses on supported iPhones. You can also follow the entire lesson using text.

## Device previews

### iPhone · iOS 17+

Follow the timeline, rebuild the four notes, then compare two days. On a supported iPhone, hold the device and compare the single pulse at dawn with four pulses at the afternoon peak. Sound and haptics can be switched off independently.

![Three narrow layouts showing the Jakarta timeline, four note sliders and a final comparison with the peak moving from 14:00 to 18:00.](docs/iphone-layout.png)

*These SwiftUI content previews were rendered on macOS at a width of 375 points. Native iPhone controls, navigation bars and safe areas may differ.*

### Apple Watch · design concept

Airloom has no watchOS target yet. This concept shows one reading at a time, with the note and pulse count visible together. The proposed Replay button would repeat that reading on the wrist.

![Four Apple Watch concepts showing Jakarta at 06:00, 14:00, 18:00 and 22:00 with one, four, three and two pulses respectively.](docs/watch-concept.png)

### iPad and Mac · iPadOS 17+ and macOS 14+

With at least 800 points of content width, the skyline sits alongside the lesson. Narrow windows and accessibility text sizes stack the content vertically. Mac windows at least 1040 points wide also show a lesson sidebar at standard text sizes. Select a note below the graph to replay it. The wide preview below was rendered on macOS.

![The Jakarta timeline at dawn. The first reading is 42 ISPU at 06:00. The line rises to its peak at 14:00 and falls through the evening.](docs/jakarta-timeline.png)

## Run the app

1. Open `Airloom.xcodeproj` in Xcode and select the **Airloom** scheme.
2. Choose **My Mac** or an iPhone or iPad simulator.
3. Press **Command-R**. For a physical device, select a development team and an available bundle identifier under Signing & Capabilities.

Airloom targets macOS 14, iOS 17 and iPadOS 17 or later. It uses SwiftUI and AVFoundation with no external packages. All illustrations and data are bundled with the app.

## Try the lesson

Choose **Start the lesson** to open the Jakarta timeline. Compare dawn with the afternoon, drag along the line or use **Previous** and **Next**. **Play from here** plays each remaining reading once. The chart spaces the readings by local time, while playback gives each note the same amount of time.

Choose **Rebuild the day**. Compare **First day** with **My day**, then move each slider one step per pulse. Check your notes for a shape hint and a specific correction. VoiceOver users can replay individual cues from the slider actions.

Choose **Try a different day** or skip ahead to it. Play the reordered readings, preview any time and pick the peak. The final graphs show how the same peak moves between days. The peak moves to the first time you missed, or to 18:00 if you missed 14:00 first or made no mistakes. Practice results stay in memory.

A local nearest-neighbor classifier compares the three changes between notes with six example shapes. Exact comparisons handle corrections and scoring. No pollution values are predicted.

The sliders icon opens **Sound & touch**. Preview any of the four notes and count the pulses. Change the playback interval, mute sound or toggle haptics on supported devices. VoiceOver can adjust the chart one reading at a time. At XXXL and larger text sizes, a list replaces the chart. Reduce Motion keeps the particles still.

## Explore on your own

- **Learn the cues** lets you compare dawn and afternoon before starting the timeline.
- **Compare cities** shows simulated PM2.5 concentrations at 14:00 local time in Jakarta, Tokyo, New York, London, New Delhi and Sydney. Choose any two cities to see their skylines and the difference in µg/m³.
- **Atmosphere Lab** lets you change the number and drift speed of the particles. The dots illustrate motion and density.
- **Jakarta timeline** and **Find the peak** open directly for practice.

The Jakarta lesson uses ISPU, Indonesia’s air pollution index. The city comparison uses a separate concentration scale. All values are fictional and unsuitable for health or travel decisions. The app works offline, collects no analytics and uses no account or location. Settings last for the current session.

## Development

Run `sh Tests/check.sh` on a Mac with Swift Command Line Tools. It checks time mapping, playback, quiz retries, all 256 note combinations, contour matching, second-day peak selection, all 30 ordered city pairs and the four generated audio buffers, then compiles the macOS app. The tests do not play audio or launch the app.

See the [design and flow review](docs/design-review.md) for implementation decisions and remaining device checks.

## Credits

Concept and direction by Gusti Surya Aditama. [Airloom in Figma](https://www.figma.com/design/R1c83Bihlhl95LQtoNkG5x/Airloom?node-id=50-2).

AI assisted with the prototype design, illustrations, logo, Swift implementation, Xcode configuration, tests and documentation.
