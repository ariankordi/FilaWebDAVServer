# Fila Fork for WebDAV Server

This fork adds a thin app that just runs a WebDAV server, and is made to work with [TrollStore-tvOS](https://github.com/straight-tamago/TrollStore-tvOS).

## Overview

**Download in [Releases](https://github.com/ariankordi/Fila/releases)** (_Tested on: iPhone 8 @ iOS 16.5, Apple TV 4K 2021 @ tvOS 16.6_)

The server is made with SwiftUI, so as well as working on tvOS, it should also work on iOS.

If you have trouble connecting to or using the WebDAV server... I did as well. I noticed that it only works if I connect with Finder. cURL or the web browser don't show me anything useful, responds 404 for some reason. I'm not sure why...

<img height="400" alt="IMG_0039" src="https://github.com/user-attachments/assets/c153bbbe-b5a8-4ca6-9810-18150cf27ac0" />

<img height="400" alt="Screenshot 2026-12-29 at 9 06 24 PM" src="https://github.com/user-attachments/assets/cf8258a8-c46f-440d-a849-f90035fb597f" />

## Backstory
I was looking in desperation for a way to supervise my Apple TV 4K, so I could do a delay OTA update.

However, for some reason, both Apple TV 4K units I bought on eBay were on a weird MDM profile belonging to `applevideoorg+charter@gmail.com` (Charter Communications, Inc.).

<img width="800" alt="image" src="https://github.com/user-attachments/assets/4868fca2-8da2-4cf3-93c8-cf154da30fa5" />

It imposed zero restrictions on the device, but it came back after a reset and disallowed me from registering in Apple Configurator 2 (and the MDM didn't make it supervised). The Apple TV also has no backups, so no tools can add it. AAARGHHHHHHHHH

Luckily I already had TrollStore (though I suppose it would also work if jailbroken), but didn't find any existing "BullshitBox" app with supervision features that worked on tvOS. That was to be expected, but I couldn't even find anything allowed filesystem access.

In the end, instead of making a major port of an app, I chose to make this thin WebDAV shell that lets you make the modifications you want on your PC, so you wouldn't have to fiddle around with the remote or whatever.

<img width="600" alt="Screenshot 2026-12-29 at 9 02 42 PM" src="https://github.com/user-attachments/assets/66da310f-5802-4f43-a000-8581b219ca06" />

After Claude slopped this up for me, the CloudConfigurationInfo.plist was right where I expected it to be on iOS, took all of the same values, and delayed OTAs worked perfectly after supervising and restarting. :)

<img width="600" alt="image" src="https://github.com/user-attachments/assets/953459ed-bc66-4367-8c5a-888e2e8a54e5" />


## Upstream?

If [Lakr](https://github.com/Lakr233) wants me to submit this as a PR, I happily will. Otherwise, I guess it'll stay its own thing for the moment.

