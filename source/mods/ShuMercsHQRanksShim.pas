unit ShuMercsHQRanksShim;

{$I GameOptions.inc}

// Compatibility layer for ShuMercsHQ_Ranks.dll. The mod's display and
// Protectorate simulation hooks are not part of this first portable pass.
interface

{$IFDEF NATIVE_SHUMERCS_HQ_RANKS}
procedure RegisterShuMercsHQRanksShim;
procedure ResetShuMercsHQRanksShim;
{$ENDIF}

implementation

{$IFDEF NATIVE_SHUMERCS_HQ_RANKS}
uses
  EC_Expression,
  NativeScriptLibrary;

type
  TRankEntry = record
    ShipId: Integer;
    Rank: Integer;
  end;

var
  RankEntries: array of TRankEntry;
  PlayerEmblemEnabled: Boolean;
  ProtectorateKC: Integer;
  GuestShip: PtrUInt;

procedure SF_RanksInit(av: array of TVarEC; Code: TCodeEC);
begin
  // The DLL's positive result tells the script to continue its rank setup.
  // Return 2 to avoid the DLL's special image-warning path (result 1).
  av[0].SetInt(2);
end;

procedure SF_RanksSet(av: array of TVarEC; Code: TCodeEC);
var
  ShipId, Rank, I: Integer;
begin
  ShipId := av[1].GetInt;
  Rank := av[2].GetInt;
  av[0].SetInt(0);
  if (ShipId = 0) or (Rank < 0) or (Rank > 8) then
    Exit;
  for I := 0 to High(RankEntries) do
    if RankEntries[I].ShipId = ShipId then
    begin
      RankEntries[I].Rank := Rank;
      av[0].SetInt(1);
      Exit;
    end;
  I := Length(RankEntries);
  SetLength(RankEntries, I + 1);
  RankEntries[I].ShipId := ShipId;
  RankEntries[I].Rank := Rank;
  av[0].SetInt(1);
end;

procedure SF_RanksClear(av: array of TVarEC; Code: TCodeEC);
begin
  RankEntries := nil;
  av[0].SetInt(1);
end;

procedure SF_RanksImages(av: array of TVarEC; Code: TCodeEC);
begin
  // No custom rank atlas is loaded by the FPC renderer yet.
  av[0].SetInt(0);
end;

procedure SF_WarBarInit(av: array of TVarEC; Code: TCodeEC);
begin
  // Disable only the custom DLL-drawn panel; the script checks this result.
  av[0].SetInt(0);
end;

procedure SF_WarBarShow(av: array of TVarEC; Code: TCodeEC);
begin
  av[0].SetInt(0);
end;

procedure SF_PlayerEmblem(av: array of TVarEC; Code: TCodeEC);
begin
  PlayerEmblemEnabled := av[2].GetInt <> 0;
  av[0].SetInt(1);
end;

procedure SF_FactionInit(av: array of TVarEC; Code: TCodeEC);
begin
  // A zero mask reports the missing faction UI hooks instead of claiming
  // that the ten native faction panels were initialized.
  av[0].SetInt(0);
end;

procedure SF_FactionRefresh(av: array of TVarEC; Code: TCodeEC);
begin
  av[0].SetInt(0);
end;

procedure SF_StarPresence(av: array of TVarEC; Code: TCodeEC);
begin
  av[0].SetInt(0);
end;

procedure SF_StarCount(av: array of TVarEC; Code: TCodeEC);
begin
  av[0].SetInt(0);
end;

procedure SF_KCSet(av: array of TVarEC; Code: TCodeEC);
begin
  ProtectorateKC := av[1].GetInt;
  av[0].SetInt(1);
end;

procedure SF_GuestSet(av: array of TVarEC; Code: TCodeEC);
begin
  GuestShip := av[1].GetDword;
  av[0].SetInt(1);
end;

procedure ResetShuMercsHQRanksShim;
begin
  RankEntries := nil;
  PlayerEmblemEnabled := False;
  ProtectorateKC := 0;
  GuestShip := 0;
end;

procedure RegisterShuMercsHQRanksShim;
  procedure Add(const Signature: WideString; Callback: TExpressionCallback);
  begin
    RegisterNativeScriptFunction('ShuMercsHQ_Ranks', Signature, Callback);
  end;
begin
  Add('int,ProtRanksInit', @SF_RanksInit);
  Add('int,ProtRanksSet,int,int', @SF_RanksSet);
  Add('int,ProtRanksClear', @SF_RanksClear);
  Add('int,ProtRanksImages', @SF_RanksImages);
  Add('int,ProtWarBarInit', @SF_WarBarInit);
  Add('int,ProtWarBarShow,int,int', @SF_WarBarShow);
  Add('int,ProtPlayerEmblem,dword,int', @SF_PlayerEmblem);
  Add('int,ProtFactionInit', @SF_FactionInit);
  Add('int,ProtFactionRefresh', @SF_FactionRefresh);
  Add('int,ProtStarPresence,dword', @SF_StarPresence);
  Add('int,ProtStarCount,dword', @SF_StarCount);
  Add('int,ProtKCSet,int', @SF_KCSet);
  Add('int,ProtGuestSet,dword', @SF_GuestSet);
end;

{$ENDIF}

end.

