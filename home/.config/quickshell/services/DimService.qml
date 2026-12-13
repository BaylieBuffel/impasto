// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   D I M   S E R V I C E                                                  │
// │   every screen and the fan lights at 1 %, and back                       │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma Singleton

import QtQuick
import Quickshell

// Takes every screen and the case fans' lights to `floor`, and puts them
// back. The levels they had are stored, so a reload or a restart while
// dimmed can still undo it.
Singleton {
    id: root

    readonly property int floor: 1
    readonly property bool on: SettingsService.dimmed

    function toggle(): void {
        if (root.on)
            root.restore()
        else
            root.lower()
    }

    function lower(): void {
        const screens = {}
        for (const display of BrightnessService.dimmable) {
            // The level asked for, when a write is still on its way.
            screens[display.name] = display.wanted >= 0 ? display.wanted : display.percent
            display.setPercent(root.floor)
        }
        SettingsService.set("dimmedFrom", {
            fans: SettingsService.rgbFanBrightness,
            screens: screens
        })
        SettingsService.set("dimmed", true)
        RgbService.setFanBrightness(root.floor)
    }

    // Whatever was moved by hand since is left where it was put.
    function restore(): void {
        const before = SettingsService.dimmedFrom ?? ({})
        const screens = before.screens ?? ({})
        SettingsService.set("dimmed", false)
        for (const display of BrightnessService.dimmable) {
            const now = display.wanted >= 0 ? display.wanted : display.percent
            if (screens[display.name] > 0 && now <= root.floor)
                display.setPercent(screens[display.name])
        }
        if (before.fans >= 0 && SettingsService.rgbFanBrightness === root.floor)
            RgbService.setFanBrightness(before.fans)
    }
}
