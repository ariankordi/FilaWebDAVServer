# Fila Fork for WebDAV Server

This fork adds a thin app that just runs a WebDAV server, and is made to work with [TrollStore-tvOS](https://github.com/straight-tamago/TrollStore-tvOS).

## Overview

**todo Download in Releases**

_Tested on: iPhone 8 @ iOS 16.5, Apple TV 4K 2021 @ tvOS 16.6_

The server is made with SwiftUI, so as well as working on tvOS, it should also work on iOS.

If you have trouble connecting to or using the WebDAV server... I did as well. I noticed that it only works if I connect with Finder. cURL or the web browser don't show me anything useful, responds 404 for some reason. I'm not sure why...

**todo put iphone 8 and apple tv images**

## Backstory
I was looking in desperation for a way to supervise my Apple TV 4K, so I could do a delay OTA update.

However, for some reason, both Apple TV 4K units I bought on eBay were on a weird MDM profile belonging to `applevideoorg+charter@gmail.com` (Charter Communications, Inc.).

**screenshot: weird mdm on atv 4k 1 and 2 (< after erasing)**

It imposed zero restrictions on the device, but it came back after a reset and disallowed me from registering in Apple Configurator 2 (and the MDM didn't make it supervised). The Apple TV also has no backups, so no tools can add it. AAARGHHHHHHHHH

Luckily I already had TrollStore (though I suppose it would also work if jailbroken), but didn't find any existing "BullshitBox" app with supervision features that worked on tvOS. That was to be expected, but I couldn't even find anything allowed filesystem access.

In the end, instead of making a major port of an app, I chose to make this thin WebDAV shell that lets you make the modifications you want on your PC, so you wouldn't have to fiddle around with the remote or whatever.

**screenshot of the app running to get. profile. plists.**

After Claude slopped this up for me, the CloudConfigurationInfo.plist was right where I expected it to be on iOS, took all of the same values, and delayed OTAs worked perfectly after supervising and restarting. :)

## Upstream?

If [Lakr](https://github.com/Lakr233) wants me to submit this as a PR, I happily will. Otherwise, I guess it'll stay its own thing for the moment.

