# ShuMercsHQ ranks shim (experimental)

This integration registers the 13 native imports from `ShuMercsHQ_Ranks.dll`
so the current Rise of the Protectorate script can run without loading the
original Win32 DLL.

The portable layer keeps rank assignments in memory and implements clearing
and basic state updates. It does not draw the custom rank atlas or war bar,
and it does not implement Protectorate faction simulation, star presence, or
star counts. `ProtFactionInit` reports the missing faction hooks; the result
is expected to produce the script's built-in warning. This is an intermediate
compatibility build, not a complete port of the DLL.

The separate `ShuMercsHQ_Prot.dll` is not implemented by this shim. Its script
imports need to be added only if runtime testing confirms that library is
enabled and called on the tested path.

