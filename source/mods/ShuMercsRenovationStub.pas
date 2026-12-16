unit ShuMercsRenovationStub;

{$I GameOptions.inc}

// Experimental import shim for ShuMercs Renovation.
//
// This unit supplies script imports so that the FPC script loader can resolve
// ShuMercs_Renovation.dll without attempting to load its Win32 PE DLL on
// Android. Most exports remain placeholders; verified behaviors are ported
// incrementally against the FPC game model.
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
  aGalaxy,
  aItem,
  aPlayer,
  aShip,
  EC_Expression,
  GameObjectRegistry,
  NativeScriptLibrary;

const
  RENOP_TRACKED_CAPACITY = 64;

var
  RenOpTrackedObjects: array[0..RENOP_TRACKED_CAPACITY - 1] of PtrUInt;
  RenOpTrackedObjectCount: Integer;
  RenOpTrackedIds: array[0..RENOP_TRACKED_CAPACITY - 1] of PtrUInt;
  RenOpTrackedIdCount: Integer;

procedure SF_ReturnZero(av: array of TVarEC; Code: TCodeEC);
begin
  // NativeScriptLibrary passes the result cell in av[0].
  av[0].SetInt(0);
end;

procedure SF_RenStarDays(av: array of TVarEC; Code: TCodeEC);
var
  Star: TStar;
  StarAddress: Pointer;
begin
  // The original export reads TStar.DaysSincePlayerVisit at x86 offset $70.
  // TStar is owned by Galaxy.Stars rather than GameObjectRegistry, so verify
  // membership before checking the class or reading its fields.
  av[0].SetInt(-1);
  StarAddress := Pointer(PtrUInt(av[1].GetDword));
  Star := nil;
  if (StarAddress = nil) or not IsLiveGameObject(Galaxy) then
    Exit;
  if (Galaxy.Stars = nil) or (Galaxy.Stars.IndexOf(StarAddress) < 0) then
    Exit;
  if TObject(StarAddress) is TStar then
    Star := TStar(StarAddress);
  if Star <> nil then
    av[0].SetInt(Star.DaysSincePlayerVisit);
end;

function TryGetShip(ShipValue: PtrUInt; out Ship: TShip): Boolean;
var
  ShipObject: TObject;
begin
  Ship := nil;
  Result := False;
  if (ShipValue = 0) or not IsLiveGameObject(Pointer(ShipValue)) then
    Exit;
  ShipObject := TObject(Pointer(ShipValue));
  if not (ShipObject is TShip) then
    Exit;
  Ship := TShip(ShipObject);
  Result := True;
end;

function TryGetShipDropItem(ShipValue, ItemValue: PtrUInt; out Ship: TShip; out Item: TItem): Boolean;
var
  ItemObject: TObject;
begin
  Item := nil;
  Result := False;
  if ItemValue = 0 then
    Exit;
  if not TryGetShip(ShipValue, Ship) then
    Exit;
  if not IsLiveGameObject(Pointer(ItemValue)) then
    Exit;
  ItemObject := TObject(Pointer(ItemValue));
  if not (ItemObject is TItem) then
    Exit;
  Item := TItem(ItemObject);
  Result := Ship.GuaranteedDeathDropItems <> nil;
end;

procedure SF_RenDropHas(av: array of TVarEC; Code: TCodeEC);
var
  Ship: TShip;
  Item: TItem;
begin
  av[0].SetInt(0);
  if TryGetShipDropItem(PtrUInt(av[1].GetDword), PtrUInt(av[2].GetDword), Ship, Item) then
    av[0].SetInt(Ord(Ship.GuaranteedDeathDropItems.IndexOf(Item) >= 0));
end;

procedure SF_RenDropTake(av: array of TVarEC; Code: TCodeEC);
var
  Ship: TShip;
  Item: TItem;
  Index: Integer;
begin
  av[0].SetInt(0);
  if not TryGetShipDropItem(PtrUInt(av[1].GetDword), PtrUInt(av[2].GetDword), Ship, Item) then
    Exit;
  Index := Ship.GuaranteedDeathDropItems.IndexOf(Item);
  if Index >= 0 then
  begin
    // The original TList removes the pointer without freeing the item; the
    // script caller either drops it elsewhere or frees it after this call.
    Ship.GuaranteedDeathDropItems.Delete(Index);
    av[0].SetInt(1);
  end;
end;

procedure SF_RenCanDock(av: array of TVarEC; Code: TCodeEC);
var
  Ship: TShip;
  Player: TPlayer;
begin
  av[0].SetInt(0);
  if not TryGetShip(PtrUInt(av[1].GetDword), Ship) then
    Exit;
  Player := GetPlayer;
  if not IsLiveGameObject(Player) then
    Exit;
  if not (Player is TPlayer) then
    Exit;
  av[0].SetInt(Ord(Ship.CanDock(Player)));
end;

procedure SF_RenOp(av: array of TVarEC; Code: TCodeEC);
var
  Op: Integer;
begin
  av[0].SetInt(0);
  Op := av[1].GetInt;
  case Op of
    20:
      begin
        // The original DLL clears its tracked-object table for opcode 20.
        RenOpTrackedObjectCount := 0;
        FillChar(RenOpTrackedObjects, SizeOf(RenOpTrackedObjects), 0);
        av[0].SetInt(1);
      end;
    21:
      begin
        // Opcode 21 clears the unique enemy-ID table before a new scan.
        RenOpTrackedIdCount := 0;
        FillChar(RenOpTrackedIds, SizeOf(RenOpTrackedIds), 0);
        av[0].SetInt(1);
      end;
  end;
end;

procedure SF_RenLoadReset(av: array of TVarEC; Code: TCodeEC);
begin
  // RenLoadReset clears the DLL's process-local state after loading a save.
  // Reset the equivalent state currently owned by this portable shim.
  ResetShuMercsRenovationStub;
  av[0].SetInt(1);
end;

procedure ResetShuMercsRenovationStub;
begin
  RenOpTrackedObjectCount := 0;
  FillChar(RenOpTrackedObjects, SizeOf(RenOpTrackedObjects), 0);
  RenOpTrackedIdCount := 0;
  FillChar(RenOpTrackedIds, SizeOf(RenOpTrackedIds), 0);
end;

procedure RegisterShuMercsRenovationStub;
  procedure Add(const Signature: WideString; Callback: TExpressionCallback);
  begin
    // The path declared in Main.dat ends in ShuMercs_Renovation.dll.
    // LibraryKey() strips directories and the .dll suffix, so this name
    // matches the native library registration key used by the loader.
    RegisterNativeScriptFunction('ShuMercs_Renovation', Signature, Callback);
  end;
  procedure AddStub(const Signature: WideString);
  begin
    Add(Signature, @SF_ReturnZero);
  end;
begin
  AddStub('int,RenDllOn,int,int,int');
  AddStub('int,RenDocsWindow,int');
  AddStub('int,RenBail,int,str');
  AddStub('int,RenKit,str,str,str');
  Add('int,RenStarDays,dword', @SF_RenStarDays);
  Add('int,RenDropTake,dword,dword', @SF_RenDropTake);
  Add('int,RenDropHas,dword,dword', @SF_RenDropHas);
  AddStub('int,RenPlanetFloor,dword');
  AddStub('int,RenSquad,int,dword,str');
  AddStub('int,RenEmployer,dword,str');
  AddStub('int,RenBuyDrop,int,int,int,int,int');
  AddStub('int,RenWatch,int,dword');
  AddStub('int,RenSab,int,int,str');
  AddStub('int,RenSabOpen,int');
  Add('int,RenCanDock,dword', @SF_RenCanDock);
  Add('int,RenOp,int,dword,dword,int', @SF_RenOp);
  AddStub('int,RenSpy,int,int');
  AddStub('int,RenReloc,int,int');
  Add('int,RenLoadReset,int', @SF_RenLoadReset);
  AddStub('int,RenHQGuard,int');
  AddStub('int,RenTypeShow,int,str,str');
end;

{$ENDIF}

end.
