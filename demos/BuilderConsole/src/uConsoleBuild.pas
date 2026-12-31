{ @abstract(EpubBuilder without a window: a queue of books built one after
  another, on a machine that may have no screen - a rented one with a fast
  graphics card.)

  The owner, 2026-12-31: "I'd just need builder as a headless linux" /
  "the point of a headless builder would be to create our epubs". The
  build is EpubBuilder's own (uBuildThread): the same settings, the same
  books, the same score of a benchmark.

  SEVERAL COPIES MAY WORK ON ONE QUEUE: each takes the next book that has
  no output yet and that no other copy holds. A book is held by a folder
  beside its output ('<output>.building'), made in one step by the system,
  with a file in it written anew while the build runs; one not written for
  CLAIM_STALE_SECONDS was left by a copy that ended, and is taken over. The
  queue file itself is only read. A book whose output exists is built: the
  output is written under another name and renamed at its end. }
unit uConsoleBuild;

interface

uses
  System.SysUtils, System.Classes,
  Whisper.Types,
  uBuildThread;

type
  { One book of a queue. }
  TConsoleJob = record
    { Its title. }
    Title: string;
    { The EPUB. }
    Book: string;
    { The audio files, in reading order. }
    Audio: TArray<string>;
    { The model file ('' = none found). }
    Model: string;
    { The EPUB to write. }
    Output: string;
    { The language to transcribe in ('' = the book's). }
    Language: string;
    { The cover: '', 'book', 'audio' or a picture's path. }
    Cover: string;
    { Chapters of a file are parts. }
    Chapters: Boolean;
    { Use a saved transcript when it fits. }
    Reuse: Boolean;
    { Why it cannot be built ('' = it can). }
    Missing: string;
  end;

  { How a job ended. }
  TConsoleResult = (
    { The book was written. }
    crBuilt,
    { An error ended it. }
    crFailed,
    { Stopped from outside (Ctrl+C, SIGTERM). }
    crStopped);

  { The builder. }
  TConsoleBuilder = class
  private
    { The folder of the models. }
    FModels: string;
    { The model for every book, by name or path ('' = the queue's). }
    FModel: string;
    { The device, by name ('' = whisper.cpp's default). }
    FDevice: string;
    { The folder the books go to ('' = where the queue says). }
    FOutFolder: string;
    { Asked to stop. }
    FStop: Boolean;
    { The build that runs (nil = none). }
    FBuild: TBuildThread;
    { How far it is, %. }
    FPercent: Double;
    { The length of its audio, s. }
    FAudio: Double;
    { The lines of the book being built (nil = none): its .log. }
    FBookLog: TStringList;
    { A model's file: AName as it is, or its name in the models folder.
      @returns('' when it is not there) }
    function ModelFile(const AName: string): string;
    { A file of a queue made on this machine or on another: as the queue
      says, else by its name alone beside the queue.
      @returns(the file, there or not) }
    function QueueFile(const ABase, AName: string): string;
    { Takes AOutput for this copy.
      @returns(False when another copy holds it) }
    function Claim(const AOutput: string): Boolean;
    { Says that this copy still works on AOutput. }
    procedure ClaimBeat(const AOutput: string);
    { Gives AOutput back. }
    procedure ClaimEnd(const AOutput: string);
    { whisper.cpp's and ggml's own lines: into the --debug file, not onto
      the screen (without a listener whisper.cpp writes them there). }
    procedure WhisperLine(Sender: TObject; ALevel: TWhisperLogLevel; const AText: string);
    { One build, from start to end, with its lines on the screen. }
    function Run(const AJob: TConsoleJob; ABenchmark: Boolean; out ASummary: TBuildSummary): TConsoleResult;
  public
    { ADevice, AModel, AModels, AOutFolder: '' = the default (FDevice ...). }
    constructor Create(const AModels, AModel, ADevice, AOutFolder: string);
    { Frees what is held. }
    destructor Destroy; override;
    { A line on the screen, and in the book's log. }
    procedure Say(const AText: string);
    { Loads whisper.cpp and says what this machine has.
      @returns(False when nothing can be built, said why) }
    function Prepare: Boolean;
    { Reads a queue file of EpubBuilder's or PublicRead's.
      @returns(its books) }
    function LoadQueue(const AFileName: string): TArray<TConsoleJob>;
    { One book given on the command line, checked as a queue's. }
    function OneJob(const ABook, AOutput, ALanguage: string; const AAudio: TArray<string>): TConsoleJob;
    { Says what would be built, and what is there already. }
    procedure List(const AJobs: TArray<TConsoleJob>);
    { Builds every book of AJobs that is not built and not held by
      another copy; then waits for those, and builds one whose copy ended.
      @returns(the exit code: 0 = none failed, 1 = some did, 2 = stopped) }
    function Build(const AJobs: TArray<TConsoleJob>): Integer;
    { Runs benchmark AOption (1 .. 4 of BENCH_NAMES; 0 = all four): the
      score is EpubBuilder's.
      @returns(the exit code) }
    function Benchmark(AOption: Integer): Integer;
    { Ends the build that runs; the parts transcribed are kept. }
    procedure Stop;
  end;

implementation

uses
  System.Math, System.StrUtils, System.DateUtils, System.IOUtils, System.JSON,
  FFmpeg.API,
  Whisper.API, Whisper.Core,
  uDebugLog, uVersion, uMachine, uGpuPower, uBuildBase;

const
  { After an output's name: the folder that says a copy is building it. }
  CLAIM_SUFFIX = '.building';
  { The file in it, written anew while the build runs. }
  CLAIM_BEAT = 'still-going.txt';
  { How often it is written, s. }
  CLAIM_BEAT_SECONDS = 15;
  { Not written for so long: the copy that made it ended. }
  CLAIM_STALE_SECONDS = 180;
  { Between two looks at the books other copies hold, s. }
  WAIT_SECONDS = 5;
  { A line about how far a build is, each so many seconds. }
  PROGRESS_SECONDS = 60;
  { After an output's name: the build's lines, as EpubBuilder keeps them. }
  LOG_SUFFIX = '.log';
  { Beside the queue file: pictures chosen as covers, when there is one. }
  COVERS_FOLDER = 'Covers';
  { The benchmarks' books go here, and are deleted again. }
  BENCH_BOOKS = 'Benchmarks';

{ ASeconds as h:mm:ss. }
function Clock(ASeconds: Double): string;
var
  S: Int64;
begin
  S := Round(ASeconds);
  Result := Format('%d:%.2d:%.2d', [S div 3600, (S div 60) mod 60, S mod 60]);
end;

{ The last name of a path written on any system. }
function LastName(const APath: string): string;
var
  I: Integer;
begin
  Result := APath;
  for I := Length(APath) downto 1 do
    if (APath[I] = '/') or (APath[I] = '\') then
      Exit(Copy(APath, I + 1, MaxInt));
end;

{ APath is a whole path of Windows ('E:\Books\x.epub'). }
function IsWindowsPath(const APath: string): Boolean;
begin
  Result := ((Length(APath) > 2) and (APath[2] = ':')) or StartsStr('\\', APath);
end;

{ TConsoleBuilder }

constructor TConsoleBuilder.Create(const AModels, AModel, ADevice, AOutFolder: string);
begin
  inherited Create;
  FModels := AModels;
  if FModels = '' then
  begin
    // beside the program: a folder "models", else the program's own
    FModels := TPath.Combine(ExtractFileDir(ExpandFileName(ParamStr(0))), 'models');
    if not TDirectory.Exists(FModels) then
      FModels := ExtractFileDir(ExpandFileName(ParamStr(0)));
  end;
  FModel := AModel;
  FDevice := ADevice;
  FOutFolder := AOutFolder;
  if FOutFolder <> '' then
    FOutFolder := ExpandFileName(FOutFolder);
end;

destructor TConsoleBuilder.Destroy;
begin
  FBookLog.Free;
  inherited;
end;

procedure TConsoleBuilder.Say(const AText: string);
begin
  Writeln(AText);
  Flush(Output);
  if FBookLog <> nil then
    FBookLog.Add(AText);
end;

procedure TConsoleBuilder.Stop;
begin
  FStop := True;
  if FBuild <> nil then
    FBuild.Cancel;
end;

procedure TConsoleBuilder.WhisperLine(Sender: TObject; ALevel: TWhisperLogLevel; const AText: string);
begin
  DebugLog('whisper.cpp: ' + AText);
end;

function TConsoleBuilder.Prepare: Boolean;
var
  Lib: TWhisperLib;
  Devices: TWhisperDeviceArray;
  D: TWhisperDevice;
  FF: TFFmpegLibrary;
  I: Integer;
begin
  Result := False;
  Say('BuilderConsole ' + VersionText + ' - ' + MachineText);
  try
    Lib := TWhisperLib.Load;
  except
    on E: Exception do
    begin
      Say('whisper.cpp cannot be loaded: ' + E.Message);
      Exit;
    end;
  end;
  for I := 0 to Lib.LoadLog.Count - 1 do
    DebugLog('whisper.cpp load: ' + Lib.LoadLog[I]);
  Lib.AddLogListener(WhisperLine);
  Say(Format('whisper.cpp %s from %s', [Lib.Version, Lib.LibraryFolder]));
  Devices := Lib.SelectableDevices;
  for I := 0 to High(Devices) do
    Say('  ' + WhisperDeviceText(Devices[I]));
  if not BuilderFindDevice(FDevice, D) then
  begin
    Say(Format('There is no device "%s" here: --device takes one of the names above.', [FDevice]));
    Exit;
  end;
  Say('Building on ' + BuilderDeviceText(FDevice));
  if D.DeviceType = wdtCPU then
    Say('NOTE: that is the processor, not a graphics card - many times slower.');
  Say('Models: ' + FModels);
  // now, not at each book of a queue
  FF := nil;
  try
    try
      FF := OpenBuilderFFmpeg;
      Say(FF.Description);
    except
      on E: Exception do
      begin
        Say(E.Message);
        Exit;
      end;
    end;
  finally
    FF.Free;
  end;
  Result := True;
end;

function TConsoleBuilder.ModelFile(const AName: string): string;
begin
  if AName = '' then
    Exit('');
  Result := AName;
  if FileExists(Result) then
    Exit;
  Result := TPath.Combine(FModels, LastName(AName));
  if FileExists(Result) then
    Exit;
  // "large-v3-turbo" for ggml-large-v3-turbo.bin
  Result := TPath.Combine(FModels, 'ggml-' + LastName(AName) + '.bin');
  if not FileExists(Result) then
    Result := '';
end;

function TConsoleBuilder.QueueFile(const ABase, AName: string): string;
var
  Beside: string;
begin
  Result := QueueFilePath(ABase, AName);
  if (AName = '') or FileExists(Result) then
    Exit;
  Beside := ABase + LastName(AName);
  if FileExists(Beside) then
    Result := Beside;
end;

{ Fills AJob.Missing: what AJob cannot be built without. }
procedure CheckJob(var AJob: TConsoleJob; const AModelAsked: string);
var
  I: Integer;
begin
  AJob.Missing := '';
  if not FileExists(AJob.Book) then
    AJob.Missing := 'no book ' + AJob.Book
  else if Length(AJob.Audio) = 0 then
    AJob.Missing := 'no audio is named'
  else if AJob.Output = '' then
    AJob.Missing := 'no output is named'
  else if SameFileName(ExpandFileName(AJob.Output), ExpandFileName(AJob.Book)) then
    AJob.Missing := 'its output is the book itself'
  else if AJob.Model = '' then
    AJob.Missing := IfThen(AModelAsked = '', 'no model is named (--model NAME)',
      'no model ' + LastName(AModelAsked) + ' in the models folder');
  if AJob.Missing = '' then
    for I := 0 to High(AJob.Audio) do
      if not FileExists(AJob.Audio[I]) then
        AJob.Missing := 'no audio ' + AJob.Audio[I];
end;

function TConsoleBuilder.OneJob(const ABook, AOutput, ALanguage: string;
  const AAudio: TArray<string>): TConsoleJob;
var
  I: Integer;
  Asked: string;
begin
  Result := Default(TConsoleJob);
  Result.Book := ExpandFileName(ABook);
  Result.Title := ChangeFileExt(ExtractFileName(ABook), '');
  for I := 0 to High(AAudio) do
    Result.Audio := Result.Audio + [ExpandFileName(AAudio[I])];
  if AOutput <> '' then
    Result.Output := ExpandFileName(AOutput)
  else if FOutFolder <> '' then
    Result.Output := TPath.Combine(FOutFolder, Result.Title + '.epub');
  Result.Language := ALanguage;
  Result.Chapters := True;
  Result.Reuse := True;
  Asked := IfThen(FModel = '', BENCH_DETAILED_MODEL, FModel);
  Result.Model := ModelFile(Asked);
  CheckJob(Result, Asked);
end;

function TConsoleBuilder.LoadQueue(const AFileName: string): TArray<TConsoleJob>;
var
  V: TJSONValue;
  J: TJSONObject;
  Jobs, A: TJSONArray;
  Job: TConsoleJob;
  Base, Model, Text: string;
  I, K: Integer;
begin
  Result := nil;
  Base := ExtractFilePath(ExpandFileName(AFileName));
  if TDirectory.Exists(Base + COVERS_FOLDER) then
    GCoverFolder := Base + COVERS_FOLDER;
  V := TJSONObject.ParseJSONValue(TFile.ReadAllText(AFileName, TEncoding.UTF8));
  try
    if not (V is TJSONObject) then
      raise Exception.Create('not a queue file (no JSON object)');
    if not TJSONObject(V).TryGetValue<TJSONArray>('jobs', Jobs) then
      raise Exception.Create('not a queue file (no "jobs")');
    for I := 0 to Jobs.Count - 1 do
    begin
      if not (Jobs.Items[I] is TJSONObject) then
        Continue;
      J := TJSONObject(Jobs.Items[I]);
      Job := Default(TConsoleJob);
      // as EpubBuilder has them when a queue does not say
      Job.Chapters := False;
      Job.Reuse := False;
      Text := '';
      J.TryGetValue<string>('book', Text);
      Job.Book := QueueFile(Base, Text);
      J.TryGetValue<string>('title', Job.Title);
      if Job.Title = '' then
        Job.Title := ChangeFileExt(LastName(Job.Book), '');
      if J.TryGetValue<TJSONArray>('audio', A) then
        for K := 0 to A.Count - 1 do
          Job.Audio := Job.Audio + [QueueFile(Base, A.Items[K].Value)];
      Text := '';
      J.TryGetValue<string>('output', Text);
      if (FOutFolder <> '') and (Text <> '') then
        Job.Output := TPath.Combine(FOutFolder, LastName(Text))
      else if IsWindowsPath(Text) and (PathDelim <> '\') then
        // a queue saved on Windows, built here: beside the queue
        Job.Output := Base + 'output' + PathDelim + LastName(Text)
      else
        Job.Output := QueueFilePath(Base, Text);
      J.TryGetValue<Boolean>('chapters', Job.Chapters);
      J.TryGetValue<Boolean>('useSavedTranscript', Job.Reuse);
      J.TryGetValue<string>('language', Job.Language);
      J.TryGetValue<string>('cover', Job.Cover);
      if (Job.Cover <> '') and (Job.Cover <> 'book') and (Job.Cover <> 'audio') then
      begin
        Job.Cover := QueueFile(Base, Job.Cover);
        if not FileExists(Job.Cover) then
          Job.Cover := '';
      end;
      // the model: --model, else the queue's, else the detailed one
      Model := FModel;
      if Model = '' then
        J.TryGetValue<string>('model', Model);
      if Model = '' then
        Model := BENCH_DETAILED_MODEL;
      Job.Model := ModelFile(Model);
      CheckJob(Job, Model);
      Result := Result + [Job];
    end;
  finally
    V.Free;
  end;
end;

procedure TConsoleBuilder.List(const AJobs: TArray<TConsoleJob>);
var
  I, There, Ready, Short: Integer;
  State: string;
begin
  There := 0;
  Ready := 0;
  Short := 0;
  for I := 0 to High(AJobs) do
  begin
    if (AJobs[I].Output <> '') and FileExists(AJobs[I].Output) then
    begin
      State := 'built';
      Inc(There);
    end
    else if AJobs[I].Missing <> '' then
    begin
      State := 'CANNOT: ' + AJobs[I].Missing;
      Inc(Short);
    end
    else
    begin
      State := 'to build with ' + ExtractFileName(AJobs[I].Model);
      if TDirectory.Exists(AJobs[I].Output + CLAIM_SUFFIX) then
        State := State + ' (held by a copy, or left by one that ended)';
      Inc(Ready);
    end;
    Say(Format('%4d  %s - %s', [I + 1, AJobs[I].Title, State]));
  end;
  Say(Format('%d book(s): %d built, %d to build, %d that cannot be built', [Length(AJobs), There, Ready, Short]));
end;

procedure TConsoleBuilder.ClaimBeat(const AOutput: string);
begin
  try
    TFile.WriteAllText(TPath.Combine(AOutput + CLAIM_SUFFIX, CLAIM_BEAT), MachineName + ', ' +
      FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), TEncoding.UTF8);
  except
    // a full disk ends the build itself, which says so
  end;
end;

function TConsoleBuilder.Claim(const AOutput: string): Boolean;
var
  Folder, Aside: string;
  Beat: TDateTime;
begin
  Folder := AOutput + CLAIM_SUFFIX;
  Result := CreateDir(Folder);
  if not Result and TDirectory.Exists(Folder) then
  begin
    // no beat yet: the copy that made it is about to write one
    if not FileAge(TPath.Combine(Folder, CLAIM_BEAT), Beat) then
      try
        Beat := TDirectory.GetLastWriteTime(Folder);
      except
        // given back meanwhile
        Exit;
      end;
    if SecondsBetween(Now, Beat) < CLAIM_STALE_SECONDS then
      Exit;
    // left behind: put aside (of two copies that try, one can), then anew
    Aside := Folder + '-' + TPath.GetGUIDFileName(False);
    if not RenameFile(Folder, Aside) then
      Exit;
    try
      TDirectory.Delete(Aside, True);
    except
      // left there: it holds nothing back
    end;
    Result := CreateDir(Folder);
  end;
  if Result then
    ClaimBeat(AOutput);
end;

procedure TConsoleBuilder.ClaimEnd(const AOutput: string);
begin
  try
    TDirectory.Delete(AOutput + CLAIM_SUFFIX, True);
  except
    // not deleted: it is old in CLAIM_STALE_SECONDS
  end;
end;

function TConsoleBuilder.Run(const AJob: TConsoleJob; ABenchmark: Boolean;
  out ASummary: TBuildSummary): TConsoleResult;
var
  Audio: TStringList;
  I: Integer;
  Started, LastBeat, LastSaid: TDateTime;
begin
  Audio := TStringList.Create;
  try
    for I := 0 to High(AJob.Audio) do
      Audio.Add(AJob.Audio[I]);
    FBuild := TBuildThread.Create(AJob.Book, Audio, AJob.Model, FDevice, AJob.Output, AJob.Chapters, AJob.Reuse,
      AJob.Language);
  finally
    Audio.Free;
  end;
  try
    FBuild.CoverChoice := AJob.Cover;
    FBuild.Benchmark := ABenchmark;
    FPercent := 0;
    FAudio := 0;
    FBuild.OnLog :=
      procedure(AText: string)
      begin
        Say('  ' + AText);
      end;
    FBuild.OnProgress :=
      procedure(APercent: Double)
      begin
        FPercent := APercent;
      end;
    FBuild.OnAudioLength :=
      procedure(ASeconds: Double)
      begin
        FAudio := ASeconds;
      end;
    Started := Now;
    LastBeat := Now;
    LastSaid := Now;
    if FStop then
      FBuild.Cancel;
    FBuild.Start;
    // the thread's lines come through the main thread's queue
    while not FBuild.Finished do
    begin
      CheckSynchronize(200);
      if not ABenchmark and (SecondsBetween(Now, LastBeat) >= CLAIM_BEAT_SECONDS) then
      begin
        LastBeat := Now;
        ClaimBeat(AJob.Output);
      end;
      if SecondsBetween(Now, LastSaid) >= PROGRESS_SECONDS then
      begin
        LastSaid := Now;
        // the screen only: not a line of the book's log
        Writeln(Format('  %s  %.0f %% of %s of audio', [Clock(SecondsBetween(Now, Started)), FPercent,
          Clock(FAudio)]));
        Flush(Output);
      end;
    end;
    FBuild.WaitFor;
    // what it said last
    while CheckSynchronize(0) do
      ;
    ASummary := FBuild.Summary;
    if FBuild.Succeeded then
      Result := crBuilt
    else if FStop then
      Result := crStopped
    else
      Result := crFailed;
  finally
    FreeAndNil(FBuild);
  end;
end;

function TConsoleBuilder.Build(const AJobs: TArray<TConsoleJob>): Integer;
var
  I, Built, Failed, Held, There: Integer;
  Summary: TBuildSummary;
  Outcome: TConsoleResult;
  Began, Started, Asked: TDateTime;
  Audio, Took: Double;
  // the books another copy held at the last look
  Waiting: TArray<Boolean>;
  Again: Boolean;
begin
  Built := 0;
  Failed := 0;
  Held := 0;
  There := 0;
  Audio := 0;
  Began := Now;
  Waiting := nil;
  SetLength(Waiting, Length(AJobs));
  Again := False;
  // once through the queue; then only the books other copies hold, until each
  // is built, or left behind by a copy that ended (this one builds it then)
  repeat
    for I := 0 to High(AJobs) do
    begin
      CheckSynchronize(0);
      if FStop then
        Break;
      if Again and not Waiting[I] then
        Continue;
      if (AJobs[I].Output <> '') and FileExists(AJobs[I].Output) then
      begin
        Waiting[I] := False;
        Inc(There);
        Continue;
      end;
      if Again and not TDirectory.Exists(AJobs[I].Output + CLAIM_SUFFIX) then
      begin
        // given back without a book: not tried a second time
        Waiting[I] := False;
        Inc(Failed);
        Say(Format('NOT BUILT  %s - by the other copy: %s says why', [AJobs[I].Title,
          ExtractFileName(AJobs[I].Output) + LOG_SUFFIX]));
        Continue;
      end;
      if AJobs[I].Missing <> '' then
      begin
        Inc(Failed);
        Say(Format('LEFT OUT  %s - %s', [AJobs[I].Title, AJobs[I].Missing]));
        Continue;
      end;
      ForceDirectories(ExtractFilePath(AJobs[I].Output));
      if not Claim(AJobs[I].Output) then
      begin
        Waiting[I] := True;
        Continue;
      end;
      Waiting[I] := False;
      try
        // built by another copy between the look and the claim
        if FileExists(AJobs[I].Output) then
        begin
          Inc(There);
          Continue;
        end;
        FBookLog := TStringList.Create;
        try
          Say('');
          Say(Format('=== Book %d of %d: %s (%s) ===', [I + 1, Length(AJobs), AJobs[I].Title,
            FormatDateTime('yyyy-mm-dd hh:nn', Now)]));
          Say('  ' + MachineText);
          Started := Now;
          Outcome := Run(AJobs[I], False, Summary);
          Took := MilliSecondsBetween(Now, Started) / 1000;
          case Outcome of
            crBuilt:
              begin
                Inc(Built);
                Audio := Audio + Summary.AudioSeconds;
                if Summary.SavedTranscript or (Summary.TranscribeSeconds <= 0) then
                  Say(Format('BUILT  %s in %s from its saved transcript - %.1f %% matched, %s', [AJobs[I].Title,
                    Clock(Took), Summary.Matched, Summary.Verdict]))
                else
                  Say(Format('BUILT  %s in %s - %s of audio transcribed in %s (%.1fx real time), %.1f %% matched, %s',
                    [AJobs[I].Title, Clock(Took), Clock(Summary.AudioSeconds), Clock(Summary.TranscribeSeconds),
                    Summary.AudioSeconds / Summary.TranscribeSeconds, Summary.Matched, Summary.Verdict]));
              end;
            crFailed:
              begin
                Inc(Failed);
                Say(Format('FAILED  %s - %s', [AJobs[I].Title, Summary.Error]));
              end;
            crStopped:
              Say(Format('STOPPED  %s - the parts transcribed are kept, the next run goes on from them',
                [AJobs[I].Title]));
          end;
          try
            FBookLog.SaveToFile(AJobs[I].Output + LOG_SUFFIX, TEncoding.UTF8);
          except
            on E: Exception do
              Writeln('Its log was not kept: ', E.Message);
          end;
        finally
          FreeAndNil(FBookLog);
        end;
      finally
        ClaimEnd(AJobs[I].Output);
      end;
    end;
    Held := 0;
    for I := 0 to High(Waiting) do
      if Waiting[I] then
        Inc(Held);
    if (Held > 0) and not FStop then
    begin
      if not Again then
      begin
        Say('');
        Say(Format('Waiting for %d book(s) another copy is building; one that ended without giving its book back is ' +
          'taken over after %d minutes (Ctrl+C: not to wait)', [Held, CLAIM_STALE_SECONDS div 60]));
      end;
      Again := True;
      Asked := Now;
      while not FStop and (SecondsBetween(Now, Asked) < WAIT_SECONDS) do
        CheckSynchronize(200);
    end;
  until FStop or (Held = 0);
  Say('');
  Took := MilliSecondsBetween(Now, Began) / 1000;
  Say(Format('%d built (%s of audio in %s%s), %d there already, %d held by another copy, %d failed or left out',
    [Built, Clock(Audio), Clock(Took), IfThen((Built > 0) and (Took > 0), Format(' = %.1fx real time in all',
    [Audio / Max(Took, 0.001)]), ''), There, Held, Failed]));
  if FStop then
    Result := 2
  else if Failed > 0 then
    Result := 1
  else
    Result := 0;
end;

function TConsoleBuilder.Benchmark(AOption: Integer): Integer;
var
  I, First, Last, Card: Integer;
  Job: TConsoleJob;
  Summary: TBuildSummary;
  Outcome: TConsoleResult;
  Cards: TArray<TGpuPower>;
  Lines: TStringList;
  D: TWhisperDevice;
  Line, Folder, Model: string;
begin
  Result := 0;
  First := AOption;
  Last := AOption;
  if AOption = 0 then
  begin
    First := 1;
    Last := 4;
  end;
  Folder := FOutFolder;
  if Folder = '' then
    Folder := GetCurrentDir;
  // a folder of this copy's own: two at once must not write one book
  Folder := TPath.Combine(TPath.Combine(Folder, BENCH_BOOKS), TPath.GetGUIDFileName(False));
  ForceDirectories(Folder);
  Lines := TStringList.Create;
  try
    for I := First to Last do
    begin
      if FStop then
        Break;
      Model := IfThen(BENCH_DETAILED[I], BENCH_DETAILED_MODEL, BENCH_QUICK_MODEL);
      Job := Default(TConsoleJob);
      Job.Title := REFERENCE_TEXTS[BENCH_REFS[I]].Title;
      Job.Book := FindReferenceFile(REFERENCE_TEXTS[BENCH_REFS[I]].Book);
      Job.Audio := [FindReferenceFile(REFERENCE_TEXTS[BENCH_REFS[I]].Audio)];
      Job.Model := ModelFile(Model);
      Job.Output := TPath.Combine(Folder, Format('%s (%s).epub', [Job.Title, BENCH_NAMES[I]]));
      Job.Chapters := True;
      Job.Language := 'en';
      if (Job.Book = '') or (Job.Audio[0] = '') then
        Job.Missing := Format('its files are not in %s beside the program', [REFERENCE_FOLDER])
      else
        CheckJob(Job, Model);
      if Job.Missing <> '' then
      begin
        Result := 1;
        Lines.Add(Format('%-26s not run: %s', [BENCH_NAMES[I], Job.Missing]));
        Continue;
      end;
      Say('');
      Say(Format('=== Benchmark: %s (%s) ===', [BENCH_NAMES[I], FormatDateTime('yyyy-mm-dd hh:nn', Now)]));
      GpuPowerStart;
      Outcome := Run(Job, True, Summary);
      Cards := GpuPowerStop;
      if (Outcome <> crBuilt) or (Summary.BenchSeconds <= 0) then
      begin
        Result := 1;
        Lines.Add(Format('%-26s no score: %s', [BENCH_NAMES[I], IfThen(FStop, 'stopped', Summary.Error)]));
        Continue;
      end;
      Line := Format('%-26s %s  %.1fx real time, %.1f %% of the words', [BENCH_NAMES[I],
        BenchScore(Summary.BenchSeconds), Summary.BenchAudioSeconds / Summary.BenchSeconds,
        Summary.BenchMatched * 100 / Max(1, Summary.BenchWords)]);
      if BuilderFindDevice(FDevice, D) and (D.DeviceType <> wdtCPU) then
      begin
        Card := GpuPowerFind(Cards, D.Description);
        if Card >= 0 then
          Line := Line + Format(', %d W (highest %d, limit %d)', [Cards[Card].MedianW, Cards[Card].PeakW,
            Cards[Card].LimitW]);
      end;
      Lines.Add(Line);
      Say('Score - ' + Line);
    end;
    Say('');
    Say('Benchmarks on ' + BuilderDeviceText(FDevice) + ':');
    for I := 0 to Lines.Count - 1 do
      Say('  ' + Lines[I]);
  finally
    Lines.Free;
    try
      TDirectory.Delete(Folder, True);
    except
      on E: Exception do
        Say('The benchmarks'' books are still in ' + Folder + ' (' + E.Message + ')');
    end;
  end;
  if FStop then
    Result := 2;
end;

end.
