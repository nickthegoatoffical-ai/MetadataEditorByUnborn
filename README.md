# MetadataEditorByUnborn — Android / VR (Meta Quest)

Android port of the Windows tool **MetaDataStringEditor** (original edited by *fate* to decrypt
metadatas). It opens a Unity IL2CPP `global-metadata.dat`, lets you edit the string literals and
saves the file back.

It is a normal 2D Android app. On a Meta Quest (Horizon OS) it opens as a floating panel you use
with the controller laser; on a phone/tablet it behaves like any other app. The UI uses large
touch targets, a dark theme and the system keyboard.

## What was ported

| Windows tool | Android app |
|---|---|
| Plain, XOR (1/2/3-8/… byte keys, key library) and AES-128 (ECB/CBC) protected metadata | same detection, same key library |
| Re-applies the detected protection on save | same |
| String list, search next, double-click to edit | tap a row to edit, search ▲/▼, *Go to index* |
| Revert, copy text / hex / Base64 | same (per string, plus *Revert all*) |
| Export diagnostic text | *More → Export all strings as text* |
| Log console | *More → View log* (or tap the bottom line) |
| Edits to non-text entries | edit as hex |

Intentional differences from the C# code (the engine is in `engine/`, plain Java, unit-tested):

* string literals > 40,960 bytes are kept (the original silently emptied them);
* AES: the unencrypted tail (< 16 bytes) is preserved;
* decryption is tried even for low-entropy files (the old entropy gate made single-byte-XOR files
  undecryptable);
* when no valid header is found the file opens **read-only** (readable-text extraction only);
* before an in-place *Save*, the original file is copied to
  `Android/data/com.UnbornsMetadataEditor/files/backups/` on the device.

## Build the APK

No Android SDK is needed on your machine if you use option A.

**A. GitHub Actions (no local setup)**
1. Create a new GitHub repository and upload the contents of this folder (keep `.github/`).
2. Open the **Actions** tab → *Build APK* → run it (it also runs on every push).
3. Download the `MetaDataStringEditorVR-debug-apk` artifact → inside is `app-debug.apk`.

**B. Android Studio**
Open this folder → *Build → Build APK(s)*. Output: `app/build/outputs/apk/debug/app-debug.apk`.

**C. Command line** (JDK 17 + Android SDK with platform 34)
```
./gradlew assembleDebug
```

The debug APK is signed with the standard debug key, which is fine for sideloading.

## Install on Quest

1. Enable developer mode for your headset in the Meta Horizon phone app.
2. Install with SideQuest, or: `adb install -r app-debug.apk`
3. In the headset: *App Library → Unknown Sources → MetadataEditorByUnborn*.

## Using it

1. **Open** → pick a `global-metadata.dat` in the system file picker (e.g. from *Downloads*).
2. Tap a row to edit; **Apply**. Edited rows show ✎.
3. **Save** writes back to the same file (a backup is kept), **Save as…** writes a new file.

Note: on Android 11+ (and Quest 3) apps cannot read other apps' private folders
(`Android/data/<game>`), so copy the metadata file somewhere the file picker can reach, edit it,
then copy it back / repack the game APK with your usual tooling.

## Tests

The engine has no Android dependencies and is tested on a plain JVM against synthetic metadata
(plain, XOR 1/2/4/5/7-byte, rolling XOR, AES-ECB/CBC, relocation, in-place edit, odd lengths,
garbage input):

```
bash core-test/run.sh
```
