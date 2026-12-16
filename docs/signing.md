# Signing

Every APK for Hamza is signed with one key. This page records which key, where it
lives, and how a build is checked against it before the file leaves this machine.

## The key

- Keystore: `/home/sandbox/keys/dostor-release.jks` (alias `dostor`)
- Certificate: `CN=Hamza Bouras, O=Dostor, L=Rabat, C=MA`, valid 13 Dec 2026 to 30 Apr 2054
- **Certificate SHA-256: `B05612D66E636335B4742EAE96A300BC5823941D4E8DFADE76E0C981809D15B4`**
- Keystore file SHA-256: `309b78c699a9594512202519a3c0c0605a4b6dbdc6ebb9193a6156252844ddc3`
- The keystore path and passwords are read from `android/key.properties`, which is
  gitignored and never committed.

This is the key that signed 2.0.0 (versionCode 2003), the build Hamza has installed.
Anything that does not match the certificate fingerprint above is the wrong key.

## Why this page exists

Builds before 2.0.0 were signed with a different key
(`8B6F382BDDFE90674BAD20E3DF8271D412EADAAE7016D614E525CE3293769D37`,
`CN=Dostor, O=MadeByHamza`), because two keystores with the same filename existed on the
machine and `key.properties` pointed at the wrong one. Android refuses to install an APK
over one signed by another key, so 2.0.0 needed a full uninstall and took the saved
articles, reading positions, appearance and text size with it. That must not happen
again.

## The rule for every build

1. Build signed with the key above and nothing else. Never the debug key, never a new one.
2. Run `tool/check_signer.sh <apk>` on the finished file. It prints the signer
   certificate SHA-256 and exits non-zero on a mismatch.
3. Put the signer certificate SHA-256 in the build report next to versionName,
   versionCode and the APK sha256.
4. Before delivering, ask which build is installed on his phone and compare. If the
   signers differ, stop and say so instead of delivering.

## Copies of the keystore on this machine

- `/home/sandbox/keys/dostor-release.jks` - the one builds use.
- `/downloads/dostor-signing/dostor-release.jks` - byte-identical copy.

There is no copy of this key outside this machine, and `/downloads` is temporary storage
on the same machine, not a backup. If this machine is reset, the key and the password in
`android/key.properties` are both gone, and every later build would need another
uninstall on his phone. Keeping a copy somewhere he owns is his decision to make; this
repo records the fingerprint so any copy can be checked against it.
