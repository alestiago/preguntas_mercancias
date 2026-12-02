# flutter_test_kit

Generic Flutter test helpers. It knows nothing about quizzes and depends on no
package of this repository.

| API | Use |
| --- | --- |
| `loadAppFonts()` | Real Roboto and Material Icons, so screenshots show real text |
| `TestViewport`, `tester.useViewport()` | Phone, tablet and large-text screens |
| `screenshotTest()`, `takeScreenshot()` | Screenshot runs of `tool/screenshots.sh` |
| `waitUntil()`, `firstWithin()` | Wait for a condition or a stream value in a `test`, failing after a timeout |
