# Airloom

Can you hear a graph? Airloom turns four simulated air pollution readings from Jakarta into a short listening exercise. As the index rises, you hear a higher note and feel more pulses on supported iPhones. You can also follow the entire lesson using text.

![The Jakarta timeline at dawn. The first reading is 42 ISPU at 06:00. The line rises to its peak at 14:00 and falls through the evening.](docs/jakarta-timeline.png)

## Run the app

1. Open `Airloom.xcodeproj` in Xcode and select the **Airloom** scheme.
2. Choose **My Mac** or an iPhone or iPad simulator.
3. Press **Command-R**. For a physical device, select a development team and an available bundle identifier under Signing & Capabilities.

Airloom targets macOS 14, iOS 17 and iPadOS 17 or later. It uses SwiftUI and AVFoundation with no external packages. All illustrations and data are bundled with the app.

## Try the lesson

Choose **Start the lesson** and compare dawn with the afternoon. Open the timeline, drag along the line or use **Previous** and **Next**. **Play from here** plays each remaining reading once. The chart spaces the readings by local time, while playback gives each note the same amount of time.

Choose **Review the pattern** to replay individual readings. Then try **Find the peak**. You can preview the cues, retry a guess or reveal the answer.

The sliders icon opens **Sensory cues**. Change the playback interval, mute sound or toggle haptics on supported devices. VoiceOver can adjust the chart one reading at a time. At accessibility text sizes, a list replaces the chart. Reduce Motion keeps the particles still.

## Explore on your own

- **Compare cities** shows simulated PM2.5 concentrations at 14:00 local time in Jakarta, Tokyo, New York, London, New Delhi and Sydney. Choose any two cities to see their skylines and the difference in µg/m³.
- **Atmosphere Lab** lets you change the number and drift speed of the particles. The dots illustrate motion and density.
- **Jakarta timeline** and **Find the peak** open directly for practice.

The Jakarta lesson uses ISPU, Indonesia’s air pollution index. The city comparison uses a separate concentration scale. All values are fictional and unsuitable for health or travel decisions. The app works offline, collects no analytics and uses no account or location. Settings last for the current session.

## Development

Run `sh Tests/check.sh` on a Mac with Swift Command Line Tools. It checks time mapping, playback, quiz retries, all 30 ordered city pairs and the four generated audio buffers, then compiles the macOS app. The tests do not play audio or launch the app.

See the [design and flow review](docs/design-review.md) for implementation decisions and remaining device checks. The image above is a macOS SwiftUI content preview.

## Credits

Concept and direction by Gusti Surya Aditama. [Airloom in Figma](https://www.figma.com/design/R1c83Bihlhl95LQtoNkG5x/Airloom?node-id=6-2).

AI assisted with the prototype design, illustrations, logo, Swift implementation, Xcode configuration, tests and documentation.
