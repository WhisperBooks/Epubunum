{ @abstract(The debug option Forget everything: a reader as first installed.)

  Zip 820 (the owner, 2026-12-19 17:07: "Add a debug option that forgets
  everything - clear all pairings, any cache, books downloaded etc").

  IN TWO STEPS. What is to go is WRITTEN DOWN when it is confirmed
  (ForgetWrite: the very files the box counted), the reader closes, and the
  NEXT START does it before anything is read (ForgetNow). Done at once, the
  reader's threads - a cover, an index, a pairing, the settings at the
  close - would write some of it back, and Windows would not delete what is
  open.

  WHAT GOES: the settings file (the pairings, the link site's key, the
  library's list and every place in it, the choices); the indexes, chapters,
  page layouts and covers beside it; the cached copies of every storage
  place; the books listed. The settings folder is SHARED with EpubBuilder
  and BookManager: nothing is deleted there, or in a cache, but files named
  as the reader names them.

  No FMX and no platform's own code: the reader gives what it knows. }
unit uForget;

interface

uses
  System.SysUtils;

type
  { What Forget everything takes, other than the settings' own. }
  TForgetPlan = record
    { Book files to delete, each by its whole name: only .epub, .m4b, .m4a,
      .mp3, and a download's unfinished .part (and its .id). }
    Files: TArray<string>;
    { The Cache folders of the storage places. }
    Caches: TArray<string>;
    { The books folders chosen in Android's picker: the right to read them
      is given back, their books are not touched. }
    Trees: TArray<string>;
  end;

  { Gives back the right to read folder ATree. }
  TForgetTree = procedure(const ATree: string);
  { Takes a line for the log. }
  TForgetLog = procedure(const AText: string);

{ Writes down what is to be forgotten at the next start.
  @param(ASettings  the settings file)
  @param(APlan  what goes besides it)
  @raises(Exception when it cannot be written: nothing is forgotten then) }
procedure ForgetWrite(const ASettings: string; const APlan: TForgetPlan);

{ There is something to be forgotten (ForgetWrite's, before this start).
  @param(ASettings  the settings file)
  @returns(so) }
function ForgetPending(const ASettings: string): Boolean;

{ Forgets it. One pass: what cannot be deleted is logged and left. A list
  not whole (its writing cut off) forgets nothing. No error leaves it.
  @param(ASettings  the settings file)
  @param(ATree  called for each of the plan's Trees (nil: not))
  @param(ALog  takes what was done) }
procedure ForgetNow(const ASettings: string; ATree: TForgetTree; ALog: TForgetLog);

{ AFile may be in a plan's Files, by its name.
  @param(AFile  a file name)
  @returns(so) }
function ForgetMayDelete(const AFile: string): Boolean;

implementation

uses
  System.Classes, System.IOUtils;

const
  { The list's first line. }
  FORGET_HEAD = 'EpubReader forget 1';
  { ... its last: without it the list is not whole. }
  FORGET_END = 'end';
  { A book file. }
  FORGET_FILE = 'file|';
  { A Cache folder. }
  FORGET_CACHE = 'cache|';
  { A books folder of Android's picker. }
  FORGET_TREE = 'tree|';

{ The list's file. }
function ForgetFile(const ASettings: string): string;
begin
  Result := ChangeFileExt(ASettings, '.forget');
end;

function ForgetMayDelete(const AFile: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(AFile));
  // (a download's: 'x.epub.part', 'x.epub.part.id')
  if Ext = '.id' then
    Exit(SameText(ExtractFileExt(ChangeFileExt(AFile, '')), '.part'));
  Result := (Ext = '.epub') or (Ext = '.m4b') or (Ext = '.m4a') or (Ext = '.mp3') or (Ext = '.part');
end;

{ AName begins as the reader names what it keeps of a book: an MD5, a dot. }
function OwnName(const AName: string): Boolean;
const
  MD5_LENGTH = 32;
var
  I: Integer;
begin
  Result := (Length(AName) > MD5_LENGTH + 1) and (AName[MD5_LENGTH + 1] = '.');
  for I := 1 to MD5_LENGTH do
    Result := Result and CharInSet(AName[I], ['0'..'9', 'a'..'f', 'A'..'F']);
end;

procedure ForgetWrite(const ASettings: string; const APlan: TForgetPlan);
var
  Lines: TStringList;

  { Adds AKind + AText, unless a line cannot hold it. }
  procedure Put(const AKind, AText: string);
  begin
    if (AText <> '') and (Pos(#10, AText) = 0) and (Pos(#13, AText) = 0) then
      Lines.Add(AKind + AText);
  end;

var
  S: string;
begin
  Lines := TStringList.Create;
  try
    Lines.Add(FORGET_HEAD);
    for S in APlan.Files do
      if ForgetMayDelete(S) then
        Put(FORGET_FILE, S);
    for S in APlan.Caches do
      Put(FORGET_CACHE, S);
    for S in APlan.Trees do
      Put(FORGET_TREE, S);
    Lines.Add(FORGET_END);
    Lines.SaveToFile(ForgetFile(ASettings), TEncoding.UTF8);
  finally
    Lines.Free;
  end;
end;

function ForgetPending(const ASettings: string): Boolean;
begin
  Result := FileExists(ForgetFile(ASettings));
end;

{ Deletes AFile; what cannot be is logged.
  @returns(it is gone) }
function Gone(const AFile: string; ALog: TForgetLog): Boolean;
begin
  Result := False;
  try
    TFile.Delete(AFile);
    Result := not FileExists(AFile);
    if not Result then
      ALog('forget: NOT deleted - ' + AFile);
  except
    on E: Exception do
      ALog('forget: NOT deleted - ' + AFile + ': ' + E.Message);
  end;
end;

{ Deletes the reader's own files in AFolder (OwnName), and the folder when
  nothing else is in it.
  @param(AWhat  what they are, for the log) }
procedure ForgetFolder(const AFolder, AWhat: string; ALog: TForgetLog);
var
  F: string;
  N: Integer;
begin
  try
    if (AFolder = '') or not TDirectory.Exists(AFolder) then
      Exit;
    N := 0;
    for F in TDirectory.GetFiles(AFolder) do
      if OwnName(ExtractFileName(F)) and Gone(F, ALog) then
        Inc(N);
    ALog(Format('forget: %s - %d file(s) deleted in %s', [AWhat, N, AFolder]));
    if Length(TDirectory.GetFileSystemEntries(AFolder)) = 0 then
      TDirectory.Delete(AFolder);
  except
    on E: Exception do
      ALog('forget: ' + AFolder + ' - ' + E.Message);
  end;
end;

{ The plan's books deleted, and their folders' rights given back.
  @param(ALines  the list, whole) }
procedure ForgetListed(ALines: TStringList; ATree: TForgetTree; ALog: TForgetLog);
var
  I: Integer;
  L: string;

  { L is of AKind: the rest of it in L. }
  function Is_(const AKind: string): Boolean;
  begin
    Result := Copy(L, 1, Length(AKind)) = AKind;
    if Result then
      Delete(L, 1, Length(AKind));
  end;

begin
  for I := 1 to ALines.Count - 2 do
  begin
    L := ALines[I];
    if Is_(FORGET_FILE) then
    begin
      if not ForgetMayDelete(L) then
        ALog('forget: not a book - left: ' + L)
      else if not FileExists(L) then
        ALog('forget: not there now: ' + L)
      else if Gone(L, ALog) then
        ALog('forget: deleted ' + L);
    end
    else if Is_(FORGET_CACHE) then
      ForgetFolder(L, 'cached copies', ALog)
    else if Is_(FORGET_TREE) and Assigned(ATree) then
      try
        ATree(L);
        ALog('forget: books folder let go of (its books are left) - ' + L);
      except
        on E: Exception do
          ALog('forget: ' + L + ' - ' + E.Message);
      end;
  end;
end;

procedure ForgetNow(const ASettings: string; ATree: TForgetTree; ALog: TForgetLog);
var
  Lines: TStringList;
  Folder, F: string;
begin
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(ForgetFile(ASettings), TEncoding.UTF8);
    except
      on E: Exception do
      begin
        ALog('forget: the list cannot be read - nothing forgotten: ' + E.Message);
        Lines.Clear;
      end;
    end;
    if (Lines.Count < 2) or (Lines[0] <> FORGET_HEAD) or (Lines[Lines.Count - 1] <> FORGET_END) then
      ALog('forget: the list is not whole - nothing forgotten')
    else
    begin
      ALog('forget: EVERYTHING is forgotten now, as confirmed before this start');
      ForgetListed(Lines, ATree, ALog);
      Folder := ExtractFilePath(ASettings);
      ForgetFolder(Folder + 'index', 'indexes', ALog);
      ForgetFolder(Folder + 'covers', 'covers', ALog);
      // the settings, and what a write of them cut off left
      try
        if FileExists(ASettings) and Gone(ASettings, ALog) then
          ALog('forget: the settings deleted - pairings, library, places, choices');
        for F in TDirectory.GetFiles(Folder, ExtractFileName(ASettings) + '.*.tmp') do
          Gone(F, ALog);
      except
        on E: Exception do
          ALog('forget: ' + E.Message);
      end;
    end;
    // once, whatever came of it
    Gone(ForgetFile(ASettings), ALog);
  finally
    Lines.Free;
  end;
end;

end.
