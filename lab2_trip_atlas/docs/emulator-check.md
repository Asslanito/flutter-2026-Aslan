# Android release check
The signed x86_64 release APK was installed on Pixel_7_API_35 with adb. The app opened its sign-in screen, accepted the demonstration credentials, displayed Kazakhstan and Japan, opened the country detail and trip editor, saved a trip with a budget of 250, displayed the success message and updated the collection badge to 1. The saved trip then appeared in My trips.

This check used ENV=demo and USE_FAKES=true. Physical-phone mobile-data and camera permission checks remain pending.
