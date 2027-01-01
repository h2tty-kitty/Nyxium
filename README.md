# Nyxium

Nyxium is an iOS app that embeds the Inferno/QEMU iPhone emulator **inside the IPA**. The guest runs locally on the iPhone; it is not streamed from a PC and does not modify the host iOS installation.

## What the current build actually runs

- An emulated iPhone with its own SpringBoard, Settings, Files and guest apps.
- A guest package manager and working Cydia support, plus a guest terminal and file transfer.
- The guest display and touch input are rendered and handled inside Nyxium.

**Important limits:** the upstream emulator currently documents an iOS 14 guest (emulated iPhone 11 / A13 platform), not an iOS 27 guest. The host app can be installed on newer iPhones, but that does not make the guest iOS 27. Sileo is not promised by this build; Cydia is the package manager documented as working.

The emulator uses software translation on iOS, so booting is slow and performance is limited. The upstream project reports a few to a few dozen frames per second depending on translation-buffer settings.

## Build the IPA

1. Open **Actions → Build Nyxium embedded iPhone VM → Run workflow**.
2. Wait for the macOS runner to compile the iOS dependencies and emulator.
3. Download the `Nyxium-unsigned-ipa` artifact from the completed run.
4. Sign/install the unsigned IPA with SideStore.

The workflow builds the actual embedded emulator library and app, then packages it as Nyxium. It does not build a fake UI-only shell.

## First launch requirements

The IPA alone is not the complete guest phone:

- The emulator requires JIT. The upstream project documents StikDebug and LocalDevVPN for this.
- You must provide your own guest image and firmware files. They are not bundled or redistributed here.
- Allow roughly 9 GB of free storage for the guest image.
- The guest image must be prepared using the upstream Inferno setup and jailbreak-bootstrap documentation. This affects only the emulated guest, not the real iPhone's system.

See the upstream instructions before attempting first boot:
- [Inferno for iPhone — setup and requirements](https://github.com/MakrSas/Inferno-iOS)
- [Inferno setup guide](https://chefkiss.dev/guides/inferno/)
- [Jailbreak bootstrap guide](https://chefkiss.dev/guides/inferno-post-setup/jailbreak-bootstrap/)

## Upstream code and licences

Nyxium's build fetches and compiles these upstream projects rather than copying their code into this repository:
- [Inferno-iOS](https://github.com/MakrSas/Inferno-iOS) — GPL-3.0
- [Inferno emulator fork](https://github.com/MakrSas/Inferno) — GPL-3.0 / AGPL-3.0 components
- [InfernoFSPatcher](https://github.com/gzz2000/InfernoFSPatcher) — AGPL-3.0

Their licences and notices remain applicable. Nyxium is an unofficial community project and is not affiliated with Apple or the upstream authors.


The build workflow pins the upstream source revisions used for each IPA build so the emulator build is repeatable.
