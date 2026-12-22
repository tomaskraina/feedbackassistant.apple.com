# Search scopes after folding or unfolding an iPhone Duo

Reported to Apple as **FB26085222**.

The app uses a two-column SwiftUI `NavigationSplitView`. Its detail list uses `.searchable` with `.automatic` placement and `.searchScopes` with `.onTextEntry` activation.

## Steps to reproduce

1. Run the `SearchScopeBarFold` scheme on an iPhone Duo simulator running iOS 27.3.
2. With the phone unfolded, tap “Search” in “Documents” and type `Plan`.
3. Confirm that “Project Plan” and the four scopes “All”, “Shared”, “Recents”, and “Personal” are visible.
4. Fold the phone while search is active. Wait for the outer display to show the app.
5. Relaunch the app while folded and repeat the search. Unfold the phone while search is active and wait for the inner display to show the app.

**Expected.** The search field remains tappable, retains `Plan`, and shows “Project Plan” as the only matching document. All four scope buttons remain visible and tappable after either display transition.

## Observed on iOS 27.3

Verified on the iPhone Duo simulator with iOS 27.3 (24C64) and Xcode 27.3 RC (27C47). `XCUIDevice.shared.hinge.angle` returned `0` and `π` at the two endpoints, and the app switched between its outer display in portrait and its inner display in landscape left.

| Transition | Observed behavior |
| --- | --- |
| Fold during search | The whole scope bar disappears from the screen and accessibility tree. |
| Unfold during search | The “Folders” sidebar covers “All.” XCTest finds the button in the accessibility tree and reports it as unhittable. “Shared,” “Recents,” and “Personal” remain visible and tappable. |

In both cases the search field stays focused with `Plan`, “Project Plan” stays visible, and the keyboard stays open. Both XCUITests fail at the scope-button assertion. The tests exercise the transitions while typing, before submitting the query.

## Media

### Fold during search

![Fold comparison: all four scopes visible before fold, entire scope bar disappears after fold](media/fold-annotated.png)

### Unfold during search

![Unfold comparison: all four scopes visible before unfold, Folders sidebar covers All scope button after unfold](media/unfold-annotated.png)

### Screen recording

[![Captioned simulator recording (click for full-resolution MP4)](media/search-scope-bar-fold-bug.gif)](media/search-scope-bar-fold-bug.mp4)

[Full-resolution MP4 (`1920 × 1440`, 30 fps)](media/search-scope-bar-fold-bug.mp4) — shows both tests using footage from the inner and outer display recordings, cut at the display changes.

## Run the XCUITests

The generated project is included. To regenerate it, run `xcodegen generate` from this folder. Select an iPhone Duo simulator in Xcode and choose Product → Test. From the command line, disable parallel testing to run on the selected simulator directly.

```sh
xcodebuild test \
  -project SwiftUI-iPhoneDuo-SearchScopeBarFoldBug.xcodeproj \
  -scheme SearchScopeBarFold \
  -destination 'platform=iOS Simulator,name=iPhone Duo' \
  -parallel-testing-enabled NO
```

Each test sets `XCUIDevice.shared.hinge.angle`, waits for the app window to get narrower or wider, and gives the new layout another half second to settle. The result bundle includes the app screenshot, accessibility tree and hinge angle before and after the transition. Teardown sets the hinge to `π` and the device orientation to portrait.
