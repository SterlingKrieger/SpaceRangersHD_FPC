unit NativeModRuntime;

{$I GameOptions.inc}

interface

procedure ResetNativeMods;

implementation

uses
{$IFDEF NATIVE_UTILITY_FUNCTIONS_PACK}
  UtilityFunctionsPack,
{$ENDIF}
{$IFDEF NATIVE_AUTOSEARCH}
  AutoSearch,
{$ENDIF}
{$IFDEF NATIVE_FEM_AGENT}
  FemAgent,
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_RENOVATION}
  ShuMercsRenovationStub,
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_HQ_RANKS}
  ShuMercsHQRanksShim,
{$ENDIF}
  NativeScriptLibrary;

procedure ResetNativeMods;
begin
{$IFDEF NATIVE_UTILITY_FUNCTIONS_PACK}
  ResetUtilityFunctionsPack;
{$ENDIF}
{$IFDEF NATIVE_AUTOSEARCH}
  ResetAutoSearch;
{$ENDIF}
{$IFDEF NATIVE_FEM_AGENT}
  ResetFemAgent;
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_RENOVATION}
  ResetShuMercsRenovationStub;
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_HQ_RANKS}
  ResetShuMercsHQRanksShim;
{$ENDIF}
end;

initialization
{$IFDEF NATIVE_UTILITY_FUNCTIONS_PACK}
  RegisterUtilityFunctionsPack;
{$ENDIF}
{$IFDEF NATIVE_AUTOSEARCH}
  RegisterAutoSearch;
{$ENDIF}
{$IFDEF NATIVE_FEM_AGENT}
  RegisterFemAgent;
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_RENOVATION}
  RegisterShuMercsRenovationStub;
{$ENDIF}
{$IFDEF NATIVE_SHUMERCS_HQ_RANKS}
  RegisterShuMercsHQRanksShim;
{$ENDIF}
end.

