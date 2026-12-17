-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │                                                                          │
-- │   P L U G I N S                                                          │
-- │   scroll overview · the workspaces as a scrolling strip                  │
-- │                                                                          │
-- │   github.com/andreumassanet/impasto                                      │
-- │                                                                          │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- hyprland-scroll-overview (built by `./setup plugins`): niri's overview, the
-- workspaces zoomed out in a strip you scroll through. SUPER + D toggles it on
-- every screen at once (keybinds.lua); a three-finger swipe up or down opens
-- and closes it on one screen.
--
-- The config is parsed once before the plugin loads and again after, so the
-- guard skips the block the first time. The shell's own overview stays on
-- SUPER + TAB.
--
-- Inside the overview: arrows move, Return picks, Escape leaves, a click
-- picks the window under it. Tune live with:
--   hyprctl eval 'hl.config({ plugin = { scrolloverview = { scale = 0.4 } } })'
if hl.plugin.scrolloverview ~= nil then
    hl.config({
        plugin = {
            scrolloverview = {
                scale         = 0.5,
                workspace_gap = 60,
                layout        = "auto",  -- vertical on a landscape screen
                wallpaper     = 2,       -- behind the strip and in each workspace
                blur          = true,    -- the one behind the strip only

                shadow = {
                    enabled = true,
                    range   = 40,
                },
            },
        },
    })

    -- Vertical, so the three-finger horizontal swipe still switches workspace
    -- (input.lua).
    hl.plugin.scrolloverview.gesture({ fingers = 3, direction = "vertical" })
end
