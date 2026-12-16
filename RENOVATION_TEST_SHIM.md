# ShuMercs Renovation import shim (experimental)

This patch registers all 21 `ShuMercs_Renovation.dll` imports declared by the
provided current `Mods/ShusRangers/ShuMercs/CFG/Main.dat`, using the exact
`int`/`dword`/`str` signatures from that file.

**This is not yet a functional port of Renovation.** Four callbacks have
portable behavior so far:

- `RenStarDays` returns `TStar.DaysSincePlayerVisit`, matching the original
  export's read of the star field at x86 offset `$70`.
- `RenDropHas` and `RenDropTake` query and detach items from a ship's
  `GuaranteedDeathDropItems` list without freeing them, matching the script's
  `ShipAddDropItem` / `FreeItem` flow.
- `RenCanDock` calls the target ship's `CanDock(GetPlayer)` method, matching the
  original virtual-method check used by the script when selecting stations.

`RenOp` is partially ported: operation codes 20 and 21 clear the two state
tables that the original DLL clears. Its other operation codes still return
zero. `RenLoadReset` clears the shim's tracked state when a save is loaded; the
original DLL resets additional state that is not modeled yet. The remaining 15
callbacks still return integer zero. Most gameplay that depends on the DLL
remains missing or degraded, and the original DLL's x86 code patches are not
reproduced.

The native library registration key is `ShuMercs_Renovation` because the
`Path` in `Main.dat` ends in `ShuMercs_Renovation.dll`; the script-side alias
`ShuMercsRenDll` resolves through the `ScriptLibs` block and its path.

The source is not compiled locally in this environment. See `BUILDING.md` for
the required toolchain and CI build path.
