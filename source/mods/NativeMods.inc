// Native DLL replacements are compiled by default. Uncomment a switch
// below or pass it with FPC's -d option to omit an integration.
// {$DEFINE DISABLE_UTILITY_FUNCTIONS_PACK}
// {$DEFINE DISABLE_AUTOSEARCH}
// {$DEFINE DISABLE_FEM_AGENT}

{$IFNDEF DISABLE_UTILITY_FUNCTIONS_PACK}
  {$DEFINE NATIVE_UTILITY_FUNCTIONS_PACK}
  {$DEFINE NATIVE_SCRIPT_MODS}
{$ENDIF}
{$IFNDEF DISABLE_AUTOSEARCH}
  {$DEFINE NATIVE_AUTOSEARCH}
  {$DEFINE NATIVE_SCRIPT_MODS}
{$ENDIF}
{$IFNDEF DISABLE_FEM_AGENT}
  {$DEFINE NATIVE_FEM_AGENT}
  {$DEFINE NATIVE_SCRIPT_MODS}
{$ENDIF}

// Experimental ShuMercs Renovation import shim. This resolves the 21 script
// imports but does not yet reproduce the original DLL's gameplay behavior.
// {$DEFINE DISABLE_SHUMERCS_RENOVATION}
{$IFNDEF DISABLE_SHUMERCS_RENOVATION}
  {$DEFINE NATIVE_SHUMERCS_RENOVATION}
  {$DEFINE NATIVE_SCRIPT_MODS}
{$ENDIF}

// Experimental imports for the current Rise of the Protectorate rank DLL.
// {$DEFINE DISABLE_SHUMERCS_HQ_RANKS}
{$IFNDEF DISABLE_SHUMERCS_HQ_RANKS}
  {$DEFINE NATIVE_SHUMERCS_HQ_RANKS}
  {$DEFINE NATIVE_SCRIPT_MODS}
{$ENDIF}

