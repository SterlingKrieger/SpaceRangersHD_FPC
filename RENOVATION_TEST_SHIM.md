# ShuMercs Renovation import shim (experimental)

This patch registers all 21 `ShuMercs_Renovation.dll` imports declared by the
provided current `Mods/ShusRangers/ShuMercs/CFG/Main.dat`, using the exact
`int`/`dword`/`str` signatures from that file.

**This is not yet a functional port of Renovation.** `RenStarDays` now returns
`TStar.DaysSincePlayerVisit`, matching the original export's read of the star
field at x86 offset `$70`. The other 20 callbacks still return integer zero.
This is a first behavior port; most gameplay that depends on the DLL remains
missing or degraded, and the original DLL's x86 code patches are not reproduced.

The native library registration key is `ShuMercs_Renovation` because the
`Path` in `Main.dat` ends in `ShuMercs_Renovation.dll`; the script-side alias
`ShuMercsRenDll` resolves through the `ScriptLibs` block and its path.

The source is not compiled locally in this environment. See `BUILDING.md` for
the required toolchain and CI build path.
