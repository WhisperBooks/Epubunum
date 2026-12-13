{ PublicRead - which books of a reading list can be had free as a
  recording AND as a text: a console program.

  For every book of the list (TheLittleRead.json, beside this file: the
  public-domain titles of the BBC's Big Read) it asks LibriVox for the
  recordings, the Internet Archive for their downloads, Project Gutenberg
  for the texts and Open Library for the book's registry record - the
  lookups are src\uPublicRead.pas, the usage and the results file's names
  README.md. A match is a finished recording with the text it was read
  from; every match is listed, marked, most downloaded first, the other
  recordings only counted, and a book with no match is reported. Nothing is chosen among the matches yet.

  Usage:
    PublicRead <list.json> [--winner | --popular] [--download DIR]
               [--parallel N] [--model NAME] [--out FILE] [--cache DIR]
               [--only TEXT] [--delay MS] [--refresh] [--verbose]

  --winner holds the popularity contest: only the text most complete
  recordings were read from, and its recordings, the winner first.
  --popular holds no vote: the most downloaded complete recording and its
  text, alone (a set of parts counts as its least downloaded part).
  --download DIR (with one of the two) fetches each book's chosen match
  into DIR: the text's EPUB 3 and the recording's .m4b files, and writes
  DIR\PublicRead-queue.json, a queue file for EpubBuilder that names
  every file without a path - the folder can be moved as it is (--model
  NAME names the model in its jobs). The files are fetched after the last
  book is looked up, --parallel N at once (4; 1 to 8).

  Needs nothing of EpubUnum's packages: Delphi's own HTTPS and JSON. }
program PublicRead;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  System.IOUtils,
  System.DateUtils,
  System.JSON,
  uVersion in '..\common\uVersion.pas',
  // the lookups: LibriVox, the Internet Archive, Project Gutenberg, Open Library
  uPublicRead in 'src\uPublicRead.pas';

const
  { The results file's name, beside the list unless --out names another. }
  RESULTS_NAME = 'PublicRead-results.json';
  { The cache folder's name, beside the results unless --cache names another. }
  CACHE_NAME = 'PublicRead-cache';
  { Where the sites can ask about this program (sent in the User-Agent). }
  AGENT_SITE = 'https://www.epubunum.com';

{ Prints the usage. }
procedure Usage;
begin
  Writeln('PublicRead ', VersionText, ' - recordings, texts and registry records of a reading list');
  Writeln;
  Writeln('  PublicRead <list.json> [--winner | --popular] [--download DIR] [--parallel N] [--model NAME]');
  Writeln('             [--out FILE] [--cache DIR] [--only TEXT] [--delay MS] [--refresh] [--verbose]');
  Writeln;
  Writeln('  <list.json>   the reading list (TheLittleRead.json)');
  Writeln('  --winner      only the text most complete recordings were read from, and its');
  Writeln('                recordings: the winner first (solo, then several readers, then dramatic)');
  Writeln('  --popular     the most downloaded complete recording and its text, alone (a set of');
  Writeln('                parts counts as its least downloaded part)');
  Writeln('  --download DIR  with --winner or --popular: the chosen text''s EPUB and the recording''s');
  Writeln('                .m4b files into DIR, and DIR\', PUBLIC_QUEUE_NAME, ' for EpubBuilder - no');
  Writeln('                paths in it, so the folder can be moved; a file there already is kept');
  Writeln('  --parallel N  files fetched at once (default: ', PUBLIC_PARALLEL, ', at most ', PUBLIC_PARALLEL_MOST, ')');
  Writeln('  --model NAME  the Whisper model the queue''s jobs name, written as given (default: none)');
  Writeln('  --out FILE    the results file (default: ', RESULTS_NAME, ' beside the list)');
  Writeln('  --cache DIR   where the sites'' answers are kept (default: ', CACHE_NAME, ' beside the results)');
  Writeln('  --only TEXT   only the books whose title has TEXT in it');
  Writeln('  --delay MS    milliseconds waited before each request (default: ', PUBLIC_DELAY_MS, ')');
  Writeln('  --refresh     ask the sites again, whatever the cache has');
  Writeln('  --verbose     a line for every request');
end;

{ A fetcher's progress line (--verbose). }
procedure LogLine(const AText: string);
begin
  Writeln('      ', AText);
end;

{ ASeconds as h:mm. }
function HoursText(ASeconds: Integer): string;
begin
  Result := Format('%d:%.2d', [ASeconds div 3600, (ASeconds div 60) mod 60]);
end;

{ A count, or "?" when it is not known (below 0). }
function CountText(ACount: Int64): string;
begin
  if ACount < 0 then
    Result := '?'
  else
    Result := IntToStr(ACount);
end;

{ AMark added to a list of marks, a comma between. }
procedure AddMark(var AMarks: string; const AMark: string);
begin
  if AMark = '' then
    Exit;
  if AMarks <> '' then
    AMarks := AMarks + ', ';
  AMarks := AMarks + AMark;
end;

{ AValues joined by ASeparator. }
function JoinText(const AValues: TArray<string>; const ASeparator: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 0 to Length(AValues) - 1 do
  begin
    if I > 0 then
      Result := Result + ASeparator;
    Result := Result + AValues[I];
  end;
end;

{ Prints what was found for a book; AWinner: the popularity contest was
  held; APopular: and only its winner kept. }
procedure PrintBook(const ABook: TPublicBook; AWinner, APopular: Boolean);
var
  I: Integer;
  Marks, Ids, TextIds: string;
begin
  // what was left out: not finished, or no Project Gutenberg text
  Marks := '';
  if ABook.NotFinished > 0 then
    AddMark(Marks, Format('%d not finished', [ABook.NotFinished]));
  if ABook.NoText > 0 then
    AddMark(Marks, Format('%d with no Gutenberg text', [ABook.NoText]));
  if (ABook.NotWinning > 0) and APopular then
    AddMark(Marks, Format('%d less downloaded, or of no complete set', [ABook.NotWinning]))
  else if ABook.NotWinning > 0 then
    AddMark(Marks, Format('%d not of the winning text or of no complete set', [ABook.NotWinning]));
  if AWinner and ABook.Winner.Found then
  begin
    Ids := '';
    for I := 0 to Length(ABook.Winner.RecordingIds) - 1 do
    begin
      if I > 0 then
        Ids := Ids + ' + ';
      Ids := Ids + IntToStr(ABook.Winner.RecordingIds[I]);
    end;
    TextIds := '';
    for I := 0 to Length(ABook.Winner.TextIds) - 1 do
    begin
      if I > 0 then
        TextIds := TextIds + ' + ';
      TextIds := TextIds + IntToStr(ABook.Winner.TextIds[I]);
    end;
    if APopular then
      Writeln(Format('  POPULAR (%s): recording %s, text %s - %d downloads, the text of %d of the %d match(es)',
        [ABook.Winner.Voice, Ids, TextIds, ABook.Winner.Downloads, ABook.Winner.Votes, ABook.Winner.Matches]))
    else
      Writeln(Format('  WINNER (%s): recording %s, text %s - the text of %d of the %d match(es)',
        [ABook.Winner.Voice, Ids, TextIds, ABook.Winner.Votes, ABook.Winner.Matches]));
  end
  else if AWinner and ABook.Matched then
    Writeln('  NO WINNER: only parts, and no set has them all')
  else if ABook.Matched then
    Writeln(Format('  %d match(es), %d text(s)', [Length(ABook.Recordings), Length(ABook.Texts)]))
  else if Marks = '' then
    Writeln('  NO MATCH: no recording')
  else
    Writeln('  NO MATCH: no finished recording with a Gutenberg text');
  if Marks <> '' then
    Writeln('  left out: ', Marks);
  for I := 0 to Length(ABook.Recordings) - 1 do
  begin
    Marks := '';
    AddMark(Marks, ABook.Recordings[I].Language);
    if ABook.Recordings[I].Solo then
      AddMark(Marks, 'solo')
    else
      AddMark(Marks, Format('%d readers', [ABook.Recordings[I].Readers]));
    AddMark(Marks, HoursText(ABook.Recordings[I].Seconds));
    if ABook.Recordings[I].Match <> MATCH_EXACT then
      AddMark(Marks, 'title ' + ABook.Recordings[I].Match);
    if not ABook.Recordings[I].OriginalLanguage then
      AddMark(Marks, 'not the original language');
    if Length(ABook.Recordings[I].Translators) > 0 then
      AddMark(Marks, 'translation');
    if ABook.Recordings[I].Dramatic then
      AddMark(Marks, 'dramatic');
    if ABook.Recordings[I].Part then
      AddMark(Marks, 'a part');
    AddMark(Marks, Format('text %d', [ABook.Recordings[I].GutenbergId]));
    if ABook.Recordings[I].Winner and APopular then
      AddMark(Marks, 'POPULAR')
    else if ABook.Recordings[I].Winner then
      AddMark(Marks, 'WINNER');
    Writeln(Format('    recording %6d %10s  %s  [%s]', [ABook.Recordings[I].Id,
      CountText(ABook.Recordings[I].Downloads), ABook.Recordings[I].Title, Marks]));
  end;
  for I := 0 to Length(ABook.Texts) - 1 do
  begin
    Marks := '';
    AddMark(Marks, JoinText(ABook.Texts[I].Languages, '+'));
    if ABook.Texts[I].Match <> MATCH_EXACT then
      AddMark(Marks, 'title ' + ABook.Texts[I].Match);
    if ABook.Texts[I].Translated then
      AddMark(Marks, 'translation');
    // how many of the finished recordings above were read from this text
    AddMark(Marks, Format('the source of %d recording(s)', [ABook.Texts[I].Recordings]));
    Writeln(Format('    text      %6d %10s  %s  [%s]', [ABook.Texts[I].Id, CountText(ABook.Texts[I].Downloads30),
      ABook.Texts[I].Title, Marks]));
  end;
  if ABook.Registry.Found then
  begin
    Marks := '';
    AddMark(Marks, Format('first published %d', [ABook.Registry.FirstPublishYear]));
    AddMark(Marks, Format('%d editions', [ABook.Registry.Editions]));
    AddMark(Marks, Format('%d ISBNs', [ABook.Registry.IsbnCount]));
    if ABook.Registry.GutenbergConfirmed then
      AddMark(Marks, 'names a text found');
    Writeln(Format('    registry  %s  %s  [%s]', [ABook.Registry.Work, ABook.Registry.Title, Marks]));
  end
  else
    Writeln('    registry  nothing found');
  for I := 0 to Length(ABook.Errors) - 1 do
    Writeln('    NOT ASKED ', ABook.Errors[I]);
end;

{ The program: 0 when every book was looked up, 1 for a wrong command
  line, 2 when a source could not be asked for some book or a file of
  --download did not come. }
function Run: Integer;
var
  ListFile, OutFile, CacheDir, Only, Arg, Made, NoMatch, DownDir, Model, QueueFile: string;
  DelayMs, I, K, Done, Failed, WithBoth, Won, OneEach, NotReady, Parallel, FileCount, Fetched, Kept: Integer;
  FileBytes, GotBytes: Int64;
  Refresh, Verbose, Winner, Popular: Boolean;
  Books: TArray<TPublicBook>;
  Jobs, BookJobs: TArray<TPublicJob>;
  Queue: TJSONObject;
  Fetcher: TPublicFetcher;
  Root: TJSONObject;
  List, Unmatched: TJSONArray;
begin
  ListFile := '';
  OutFile := '';
  CacheDir := '';
  Only := '';
  DelayMs := PUBLIC_DELAY_MS;
  Refresh := False;
  Verbose := False;
  Winner := False;
  Popular := False;
  DownDir := '';
  Model := '';
  NotReady := 0;
  Parallel := PUBLIC_PARALLEL;
  Jobs := nil;
  I := 1;
  while I <= ParamCount do
  begin
    Arg := ParamStr(I);
    if SameText(Arg, '--refresh') then
      Refresh := True
    else if SameText(Arg, '--verbose') then
      Verbose := True
    else if SameText(Arg, '--winner') then
      Winner := True
    else if SameText(Arg, '--popular') then
    begin
      Winner := True;
      Popular := True;
    end
    else if SameText(Arg, '--download') and (I < ParamCount) then
    begin
      Inc(I);
      DownDir := ExpandFileName(ParamStr(I));
    end
    else if SameText(Arg, '--parallel') and (I < ParamCount) then
    begin
      Inc(I);
      Parallel := StrToIntDef(ParamStr(I), PUBLIC_PARALLEL);
      if Parallel < 1 then
        Parallel := 1;
      if Parallel > PUBLIC_PARALLEL_MOST then
        Parallel := PUBLIC_PARALLEL_MOST;
    end
    else if SameText(Arg, '--model') and (I < ParamCount) then
    begin
      Inc(I);
      Model := ParamStr(I);
    end
    else if SameText(Arg, '--out') and (I < ParamCount) then
    begin
      Inc(I);
      OutFile := ParamStr(I);
    end
    else if SameText(Arg, '--cache') and (I < ParamCount) then
    begin
      Inc(I);
      CacheDir := ParamStr(I);
    end
    else if SameText(Arg, '--only') and (I < ParamCount) then
    begin
      Inc(I);
      Only := LowerCase(ParamStr(I));
    end
    else if SameText(Arg, '--delay') and (I < ParamCount) then
    begin
      Inc(I);
      DelayMs := StrToIntDef(ParamStr(I), PUBLIC_DELAY_MS);
    end
    else if (Copy(Arg, 1, 2) <> '--') and (ListFile = '') then
      ListFile := Arg
    else
    begin
      Writeln('PublicRead: not understood: ', Arg);
      Usage;
      Exit(1);
    end;
    Inc(I);
  end;
  if ListFile = '' then
  begin
    Usage;
    Exit(1);
  end;
  if (DownDir <> '') and not Winner then
  begin
    Writeln('PublicRead: --download fetches the chosen match: give --winner or --popular with it');
    Exit(1);
  end;
  ListFile := ExpandFileName(ListFile);
  if not FileExists(ListFile) then
  begin
    Writeln('PublicRead: no such file: ', ListFile);
    Exit(1);
  end;
  if OutFile = '' then
    OutFile := TPath.Combine(ExtractFilePath(ListFile), RESULTS_NAME)
  else
    OutFile := ExpandFileName(OutFile);
  if CacheDir = '' then
    CacheDir := TPath.Combine(ExtractFilePath(OutFile), CACHE_NAME)
  else
    CacheDir := ExpandFileName(CacheDir);

  Books := PublicLoadList(ListFile);
  Writeln('PublicRead ', VersionText, ': ', Length(Books), ' book(s) in ', ListFile);
  Made := DateToISO8601(TTimeZone.Local.ToUniversalTime(Now), True);
  Done := 0;
  Failed := 0;
  WithBoth := 0;
  Won := 0;
  OneEach := 0;
  NoMatch := '';
  Root := TJSONObject.Create;
  Fetcher := TPublicFetcher.Create(CacheDir, Format('PublicRead/%s (+%s)', [VersionText, AGENT_SITE]));
  try
    Fetcher.DelayMs := DelayMs;
    Fetcher.Refresh := Refresh;
    if Verbose then
      Fetcher.OnLog := LogLine;
    Root.AddPair('program', 'PublicRead');
    Root.AddPair('version', VersionText);
    Root.AddPair('made', Made);
    Root.AddPair('list', ExtractFileName(ListFile));
    Root.AddPair('winnersOnly', TJSONBool.Create(Winner));
    Root.AddPair('popularOnly', TJSONBool.Create(Popular));
    List := TJSONArray.Create;
    Root.AddPair('books', List);
    Unmatched := TJSONArray.Create;
    Root.AddPair('unmatched', Unmatched);
    for I := 0 to Length(Books) - 1 do
    begin
      if (Only <> '') and (Pos(Only, LowerCase(Books[I].Title)) = 0) then
        Continue;
      Writeln;
      Writeln(Format('%s - %s (%d, %s)', [Books[I].Title, Books[I].Author, Books[I].Year, Books[I].Language]));
      PublicLookup(Fetcher, Books[I]);
      if Winner and Books[I].Matched then
        PublicPickWinner(Books[I], Popular);
      if Books[I].Winner.Found then
        Inc(Won);
      if Books[I].Winner.Found and (Length(Books[I].Recordings) = 1) and (Length(Books[I].Texts) = 1) then
        Inc(OneEach);
      PrintBook(Books[I], Winner, Popular);
      if (DownDir <> '') and Books[I].Winner.Found then
      begin
        BookJobs := PublicDownload(Fetcher, Books[I], DownDir, LogLine);
        for K := 0 to Length(BookJobs) - 1 do
        begin
          // fetched after the last book, several at once
          SetLength(Jobs, Length(Jobs) + 1);
          Jobs[Length(Jobs) - 1] := BookJobs[K];
        end;
      end;
      List.AddElement(PublicBookJson(Books[I]));
      Inc(Done);
      if Length(Books[I].Errors) > 0 then
        Inc(Failed);
      if Books[I].Matched then
        Inc(WithBoth)
      else
      begin
        Unmatched.Add(Books[I].Title);
        AddMark(NoMatch, Books[I].Title);
      end;
    end;
    TFile.WriteAllBytes(OutFile, TEncoding.UTF8.GetBytes(Root.Format(2)));
    Writeln;
    Writeln(Format('%d book(s) looked up, %d matched, %d with a source not asked', [Done, WithBoth, Failed]));
    if Popular then
      Writeln(Format('%d with a most downloaded match', [Won]))
    else if Winner then
      Writeln(Format('%d with a winner', [Won]));
    if Popular then
      Writeln(Format('%d of them one recording and one text', [OneEach]));
    if NoMatch <> '' then
      Writeln(Format('NO MATCH for %d: %s', [Done - WithBoth, NoMatch]));
    Writeln(Format('%d request(s) answered by the sites, %d from the cache (%s)',
      [Fetcher.Fetched, Fetcher.FromCache, CacheDir]));
    Writeln('Results: ', OutFile);
    if DownDir <> '' then
    begin
      QueueFile := TPath.Combine(DownDir, PUBLIC_QUEUE_NAME);
      ForceDirectories(DownDir);
      // every book's files, Parallel at once: the archive's servers differ widely in speed
      FileCount := 0;
      FileBytes := 0;
      for I := 0 to Length(Jobs) - 1 do
        for K := 0 to Length(Jobs[I].Files) - 1 do
        begin
          Inc(FileCount);
          Inc(FileBytes, Jobs[I].Files[K].Bytes);
        end;
      Writeln;
      Writeln(Format('Fetching %d file(s) into %s, %d at once - the .m4b files are %d MB; those there already are kept',
        [FileCount, DownDir, Parallel, FileBytes div (1024 * 1024)]));
      PublicFetchFiles(Jobs, Format('PublicRead/%s (+%s)', [VersionText, AGENT_SITE]), Parallel, DelayMs, LogLine,
        Fetched, Kept, GotBytes);
      for I := 0 to Length(Jobs) - 1 do
        if not Jobs[I].Ready then
        begin
          Inc(NotReady);
          Writeln('NOT QUEUED: ', Jobs[I].Title, ' - a file is missing');
        end;
      Queue := PublicQueueJson(Jobs, Model);
      try
        TFile.WriteAllBytes(QueueFile, TEncoding.UTF8.GetBytes(Queue.Format(2)));
      finally
        Queue.Free;
      end;
      Writeln(Format('%d file(s) fetched (%d MB), %d there already', [Fetched, GotBytes div (1024 * 1024), Kept]));
      Writeln(Format('%d job(s) for EpubBuilder, %d not queued (a file missing)', [Length(Jobs) - NotReady, NotReady]));
      Writeln('Queue: ', QueueFile);
    end;
  finally
    Fetcher.Free;
    Root.Free;
  end;
  if (Failed > 0) or (NotReady > 0) then
    Result := 2
  else
    Result := 0;
end;

begin
  try
    ExitCode := Run;
  except
    on E: Exception do
    begin
      Writeln('PublicRead: ', E.ClassName, ': ', E.Message);
      ExitCode := 1;
    end;
  end;
end.
