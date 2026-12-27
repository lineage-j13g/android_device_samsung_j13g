# Risks and open points

## Risks, largest first

| # | Risk | Chance | Plan if it happens |
|---|---|---|---|
| R1 | The KMS driver takes much longer than hoped | medium | Android boots without a picture meanwhile (P3); the framebuffer path (F13) stays as an emergency exit |
| R2 | Mesa 21 does not build under Android 9 | medium | Mesa 20.1 (android-x86, Pie) with Lima's later fixes |
| R3 | Lima draws parts of Android's interface wrongly | medium | Test pictures, compare with the software renderer, fix in our fork |
| R4 | Not enough memory: 459 MB, minus contiguous memory, with the normal app set | **high** | Limits in 11, then fewer apps. I expect we will have to talk about O15 again |
| R5 | Hotspot does not work with `brcmfmac` | medium | Three trials in 09, long before the ROM |
| R6 | Video library and our buffers do not fit together | medium | One copy per picture; slower, but works |
| R7 | One pixel core is too weak for a smooth interface | medium | Shorter animations, 16-bit colours, more use of the overlay layer |
| R8 | `system` gets too full | medium | Languages, double media formats, then apps |
| R9 | Something in Android insists on a modem | low | A tiny radio HAL that answers "not available" |
| R10 | The phone freezes during tests | medium | Rules in 14 |

## Open points

| # | Question | Settled in |
|---|---|---|
| Q1 | Version and features of AOSP 9's `libdrm`, `drm_hwcomposer`, Mesa (not reachable from my workspace so far) | P0 |
| Q2 | Can today's Wi-Fi firmware do a hotspot? | H |
| Q3 | Is the display's layer order free, and can the IMG layer scale? | P2 |
| Q4 | Can Lima use NV12 pictures as textures? | P4 |
| Q5 | How much contiguous memory is needed? | P4, P8 |
| Q6 | Does `RT_GROUP_SCHED` have to go? | P3 |
| Q7 | Do the four other video libraries work on 4.19? | P8 |
| Q8 | Why does S-Boot freeze with a small ramdisk? | nowhere; we live with it |
| Q9 | Exact size of `system` and `userdata` on phone B | P0 |
| Q10 | Colours and orientation of the camera pictures | not needed here |

## Would a patch to AOSP become necessary?

At the moment: **no known case.** Candidates, with the way around that is tried first:

| Place | Why it could happen | First try without a patch |
|---|---|---|
| Recovery's or charger's screen code | does not like our DRM driver | adjust our driver |
| `btlinux` | misses the moment when `hci0` appears | load the module at the right time |
| Wi-Fi HAL | does not know the way to switch firmware | our own small service |
| Settings | shows a menu for something we do not have | overlay |
| Emergency call button | cannot work without a modem | overlay; otherwise a clear note |

If one of these fails, you get the options and decide.

## Things I need from you

1. Allow the two sites in Claude's settings: at the last check they were still blocked for my workspace.
2. For trial H: 10 minutes with Alpine on phone B. I will prepare a script.
3. The two new repositories on GitHub, created empty: my session is not allowed to create any.
