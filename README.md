# Nyxium

Native SwiftUI iOS app shell and automated unsigned IPA build.

> This repository currently provides the app shell only. It does not contain CloudOS, Sileo, jailbreak functionality, or root access. Those require independently verified device/runtime compatibility.

## Build
GitHub Actions uses a macOS runner, Xcode and XcodeGen to build an unsigned iOS app and package it as an IPA. Download the `Nyxium-unsigned-ipa` artifact from the workflow run, then use SideStore to sign and install it.

## Local project generation
Install Xcode and XcodeGen, then run `xcodegen generate` and open `Nyxium.xcodeproj`.
