unit ShuMercsRenovationStub;

{$I GameOptions.inc}

// Experimental import shim for ShuMercs Renovation.
//
// This unit only supplies ABI-compatible script imports so that the FPC
// script loader can resolve ShuMercs_Renovation.dll without attempting to
// load a Win32 PE DLL on Android. It DOES NOT reproduce the DLL's gameplay
// behavior. Each export currently returns the neutral integer value 0.
//
// In particular, the original DLL patches x86 game code. Those patches must
// be reverse-engineered and reimplemented against the FPC game model before
// this becomes a functional Renovation port.

interface

{$IFDEF NATIVE_SHUMERCS_RENOVATION}
procedure RegisterShuMercsRenovationStub;
procedure ResetShuMercsRenovationStub;
{$ENDIF}

implementation

{$IFDEF NATIVE_SHUMERCS_RENOVATION}
uses
  EC_Expression,
  NativeScriptLibrary;

procedure SF_ReturnZero(av: array of TVarEC; Code: TCodeEC);
begin
  // All 21 imports declared by the supplied current Main.dat return int.
  // NativeScriptLibrary passes the result cell in av[0].
  av[0].SetInt(0);
end;

procedure ResetShuMercsRenovationStub;
begin
  // The shim has no persistent state yet.
end;

procedure RegisterShuMercsRenovationStub;
  procedure Add(const Signature: WideString);
  begin
    // The path declared in Main.dat ends in ShuMercs_Renovation.dll.
    // LibraryKey() strips directories and the .dll suffix, so this name
    // matches the native library registration key used by the loader.
    RegisterNativeScriptFunction('ShuMercs_Renovation', Signature, @SF_ReturnZero);
  end;
begin
  Add('int,RenDllOn,int,int,int');
  Add('int,RenDocsWindow,int');
  Add('int,RenBail,int,str');
  Add('int,RenKit,str,str,str');
  Add('int,RenStarDays,dword');
  Add('int,RenDropTake,dword,dword');
  Add('int,RenDropHas,dword,dword');
  Add('int,RenPlanetFloor,dword');
  Add('int,RenSquad,int,dword,str');
  Add('int,RenEmployer,dword,str');
  Add('int,RenBuyDrop,int,int,int,int,int');
  Add('int,RenWatch,int,dword');
  Add('int,RenSab,int,int,str');
  Add('int,RenSabOpen,int');
  Add('int,RenCanDock,dword');
  Add('int,RenOp,int,dword,dword,int');
  Add('int,RenSpy,int,int');
  Add('int,RenReloc,int,int');
  Add('int,RenLoadReset,int');
  Add('int,RenHQGuard,int');
  Add('int,RenTypeShow,int,str,str');
end;

{$ENDIF}

end.
