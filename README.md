# Mind Palace

Open MindPalace.xcodeproj in Xcode 26, select the MindPalace scheme and an iPhone simulator, then press ⌘R. The deployment target is iOS 17. For a physical device, select your signing team and a unique bundle identifier.

Try **Learn route** on the example. Read each scene, imagine it, then save the palace. Choose **Practice recall** and say each answer before revealing it. The last score counts a full route. Retrying a subset leaves that score intact.

For your own palace, choose **Create a palace**, name it, and paste one idea per line. Walk through a familiar space in a fixed order and write one landmark and vivid scene per idea. Save at the last stop. Cancel discards unfinished changes.

## Memory coach and pictures

On an Apple Intelligence device running iOS 26 with the language model ready, enter a landmark and optionally a cue such as “my dog Pepper loves tennis balls”. Tap **Suggest a scene**. Try another or choose **Use this scene**, then edit the wording as desired. You can also write your own scene directly.

On supported devices with Image Playground available (iOS 18.1 or later), tap **Generate picture**. The current landmark and scene seed the image. Refine the concepts in the system sheet and confirm your selection. You can also use **Choose a photo**. Editing the scene or landmark clears the picture. Save the palace on the final stop.

The simulator can exercise the fallback prompts and photo picker. Check live generation on a supported physical iPhone. Test both a self-written and a suggested scene, cancel one generation, save another, reopen the route and check that recall hides the picture until reveal.

No API key or custom backend is required. Palaces and compressed pictures share a local JSON archive in Application Support. Legacy UserDefaults routes migrate on the first successful save. The app rewrites the archive on each save, so this version is best suited to small collections.

Run the model checks from the project folder with:

```sh
swiftc MindPalace/Palace.swift Tests/main.swift -o /tmp/mind-palace-tests && /tmp/mind-palace-tests
```
