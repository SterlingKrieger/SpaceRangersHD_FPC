# ShuMercs Renovation import shim (experimental)

This patch registers all 21 `ShuMercs_Renovation.dll` imports declared by the
provided current `Mods/ShusRangers/ShuMercs/CFG/Main.dat`, using the exact
`int`/`dword`/`str` signatures from that file.

**This is not a functional port of Renovation.** Every callback returns integer
zero. The purpose is strictly diagnostic: on a build containing this patch,
the FPC script loader should be able to bind the imports without trying to load
the original Win32 PE DLL. Gameplay that depends on these imports will be
missing or degraded, and the original DLL's x86 code patches are not reproduced.

The native library registration key is `ShuMercs_Renovation` because the
`Path` in `Main.dat` ends in `ShuMercs_Renovation.dll`; the script-side alias
`ShuMercsRenDll` resolves through the `ScriptLibs` block and its path.

The patch has not been compiled or run. The present build environment has no
Android SDK/NDK and the `vendor/fpc` and `vendor/okgf` submodules in the supplied
source archive are empty. See `BUILDING.md` for the required toolchain.
