{ @abstract(One book built: the EPUB's words read, the audio transcribed part
  by part (or a saved transcript read), aligned, the book written with its
  media overlays - on a thread of its own.)

  EpubBuilder's window and BuilderConsole (no window, for a machine without
  a screen) both build with it. No window code here. Taken out of uBuilder
  in zip 867, unchanged. }
unit uBuildThread;

// TEpubBook: W1029 for its two constructors taking a string (CLAUDE.md)
{$WARN DUPLICATE_CTOR_DTOR OFF}

interface

uses
  System.SysUtils, System.Classes, System.SyncObjs,
  // TEpubDifferenceKind, TEpubBook; TEpubWriter
  Epub.Book, Epub.Writer,
  FFmpeg.API,
  Whisper.Types, Whisper.API, Whisper.Core, Whisper.Words, Whisper.Align, Whisper.AudioSet,
  uBookStyle;

type
  { The figures of one build, for the queue's report (filled by the
    thread as it goes; read in BuildDone). }
  TBuildSummary = record
    { Length of the audio, s. }
    AudioSeconds: Double;
    { Audio files. }
    Files: Integer;
    { Parts (chapters of the files, or the files). }
    Parts: Integer;
    { A saved transcript was used (no transcription). }
    SavedTranscript: Boolean;
    { Time the transcription took, s (0 with a saved transcript). }
    TranscribeSeconds: Double;
    { The model (file name; a saved transcript's own when it names one). }
    Model: string;
    { The device used, by name: whisper.cpp's default is resolved to the
      device it takes (owner: CUDA chosen by "Default" was not visible in
      the logs). }
    Device: string;
    { The device in words (WhisperDeviceText: name, card, backend, memory). }
    DeviceText: string;
    { The machine (MachineText: name, system, processor, memory). }
    Machine: string;
    { The language transcribed ('' = not given). }
    Language: string;
    { The book's title. }
    Title: string;
    { Words Whisper heard. }
    HeardWords: Integer;
    { The aligner's figures. }
    Stats: TWhisperAlignStats;
    { Not spoken words that are front and back matter. }
    EdgeWords: Integer;
    { Share of the timed words matched to what was heard, %. }
    Matched: Double;
    { 'very good', 'good', 'usable', 'poor' ('' = not aligned). }
    Verdict: string;
    { Parts transcribed at once (TBuildThread.PartsAtOnce, as many as there
      was room for; 1 = one after another). }
    AtOnce: Integer;
    { Clips written. }
    Clips: Integer;
    { Timed words the writer left out. }
    LeftOut: Integer;
    { Chapter marks written. }
    ChapterMarks: Integer;
    { The book was EPUB 2 and is EPUB 3 now. }
    Upgraded: Boolean;
    { Why it failed ('' = it did not). }
    Error: string;
    { The diagnostic switches the build ran with, in words ('' = none: a
      normal build - BuildDiagnostics). A diagnostic build is not kept in
      the build history: its speed is not a build's. }
    Diagnostic: string;
    { A benchmark's build (TBuildThread.Benchmark): the figures below are
      of chapter material only - every part (a LibriVox section) without
      its first and last BENCH_EDGE_SECONDS. }
    Benchmark: Boolean;
    { Benchmark: seconds of chapter material transcribed and timed. }
    BenchAudioSeconds: Double;
    { Benchmark: the time its transcription took (the first pass and the
      second over gaps; the time asleep not counted), s. }
    BenchSeconds: Double;
    { Benchmark: book words timed inside the chapter material (as the
      aligner counts words: split at dashes). }
    BenchWords: Integer;
    { Benchmark: of BenchWords, those heard exactly or nearly as the book
      has them. }
    BenchMatched: Integer;
  end;

  { A place where the text and the narration disagree, found by
    TBuildThread.WriteDifferences and written into the book (TEpubWriter.
    AddDifference). }
  TBuildDifference = record
    { Which side has more. }
    Kind: TEpubDifferenceKind;
    { Where, on the joined time line, 10 ms units: the extra narration's
      start (edkAudio), the end of the word read before the text not read
      (edkText). }
    Time: Int64;
    { Words of the side with more. }
    Words: Integer;
    { edkAudio: what was heard. }
    Text: string;
  end;

  { Builds one read-along EPUB on its own thread. Messages and progress
    reach the window through TThread.Queue. }
  TBuildThread = class(TThread)
  private
    { The EPUB to read. }
    FBookFile: string;
    { The audio files, in reading order. }
    FAudioFiles: TStringList;
    { The Whisper model (ggml-*.bin). }
    FModelFile: string;
    { Device name ('' = whisper.cpp's default). }
    FDevice: string;
    { The EPUB to write. }
    FOutFile: string;
    { The transcript kept beside the output (JSON, with the parts). }
    FJsonFile: string;
    { Chapters of an audio file are parts of their own. }
    FChapters: Boolean;
    { Read FJsonFile instead of transcribing when it fits the audio. }
    FReuse: Boolean;
    { The language to transcribe in, whatever the book says ('' = the
      book's own). }
    FForceLanguage: string;
    { The saved transcript's model (file name; '' = not recorded: made
      before the builder recorded it), read by ReadSaved. }
    FSavedModel: string;
    { When the saved transcript was made ('' = not recorded). }
    FSavedMade: string;
    { The book's language ('de'; '' = not given): the language Whisper is
      told, and the prompt's. }
    FLanguage: string;
    { The run in progress (for Cancel from the window). }
    FRun: TWhisperRun;
    { Seconds of audio before the part being transcribed. }
    FDoneSeconds: Double;
    { Length of the part being transcribed, s. }
    FPartSeconds: Double;
    { Length of all the audio, s. }
    FTotalSeconds: Double;
    { Receives the messages (on the main thread). }
    FOnLog: TProc<string>;
    { Receives the progress, 0 .. 100 (on the main thread). }
    FOnProgress: TProc<Double>;
    { Receives the length of the audio once it is read, s (on the main
      thread). }
    FOnAudioLength: TProc<Double>;
    { Receives what is being done now (on the main thread). }
    FOnStatus: TProc<string>;
    { Number of the part being transcribed (from 1). }
    FPartNo: Integer;
    { How many parts there are. }
    FPartCount: Integer;
    { Where the part being transcribed starts on the joined time line, s. }
    FPartOffset: Double;
    { Backing field of @link(Summary). }
    FSummary: TBuildSummary;
    { Backing field of @link(Succeeded). }
    FSucceeded: Boolean;
    { The transcription so far, part by part, beside the output
      (PartialFileOf): a build stopped part way goes on from there. }
    FPartialFile: string;
    { Time paused for the system's sleep in this run, s (not counted as
      transcribing). }
    FPausedSeconds: Double;
    { Time the parts taken from FPartialFile took to transcribe, s (earlier
      runs). }
    FPriorSeconds: Double;
    { Backing field of @link(CoverChoice). }
    FCoverChoice: string;
    { Backing field of @link(Style). }
    FStyle: TBookStyle;
    { A play: where it begins on the joined time line, the aligner's units
      (PlayBegins; -1 = not known). }
    FPlayBegins: Int64;
    { The diagnostic switches this build runs with (BuildDiagnostics; '' =
      none). With any, no saved or part-way transcript is read or kept:
      every diagnostic build transcribes all of the audio and leaves the
      next normal build nothing made with other settings. }
    FDiagnostic: string;
    { Backing field of @link(Benchmark). }
    FBenchmark: Boolean;
    { A benchmark: when the timed piece being transcribed began (0 = none
      is: BenchElapsed stands still). }
    FBenchFrom: TDateTime;
    { A benchmark: FPausedSeconds when that piece began (the time asleep
      is not the piece's). }
    FBenchPaused: Double;
    { The places WriteDifferences found, in narration order: written into
      the book (owner, 2026-12-01: "Can this be embedded in the output
      epub? ... there should be two lists - added text and added audio"). }
    FDifferences: TArray<TBuildDifference>;
    { Backing field of @link(PartsAtOnce). }
    FAtOnce: Integer;
    { TranscribeAtOnce: guards the fields below and the list of its threads
      (Cancel comes from another thread). }
    FPartsLock: TCriticalSection;
    { TranscribeAtOnce: one part is decoded at a time (one FFmpeg reader). }
    FAudioLock: TCriticalSection;
    { TranscribeAtOnce: its threads (TPartWorker). }
    FPartWorkers: TArray<TThread>;
    { TranscribeAtOnce: the audio. }
    FPartAudio: TWhisperAudioSet;
    { TranscribeAtOnce: index of the next part nobody has taken. }
    FPartNext: Integer;
    { TranscribeAtOnce: the parts' transcriptions, each until it is joined
      to those before it. }
    FPartTexts: TArray<TWhisperTranscription>;
    { TranscribeAtOnce: which of FPartTexts are there. }
    FPartReady: TArray<Boolean>;
    { TranscribeAtOnce: how much of each part is transcribed, s. }
    FPartHeard: TArray<Double>;
    { TranscribeAtOnce: the first error of a thread ('' = none). }
    FPartError: string;
    { Writes whisper.cpp's timings since the part began to the debug log
      (whisper_print_timings: fallbacks, and the time and runs of the
      encoder, the decoder and the sampling). ANote says which pass they
      are for. The fallback counts are the model's since it was loaded -
      whisper.cpp never resets them - so a part's own are the difference
      from the part before. }
    procedure LogTimings(AModel: TWhisperModel; const ANote: string);
    { Waits while the system sleeps (Steam's Game Mode: GSleepGate reset by
      the window), then counts the time in FPausedSeconds. Called between
      30 s windows and between parts. }
    procedure PausePoint;
    { Saves the parts transcribed so far (AResult, ADone of AParts) as
      FPartialFile, with the model, the language heard (ALanguage) and the
      time they took (ASeconds). }
    procedure SavePartial(const AResult: TWhisperTranscription; const AParts: TWhisperAudioPartArray;
      ADone: Integer; const ALanguage: string; ASeconds: Double);
    { The parts transcribed before (FPartialFile) when it was made from
      these parts (AParts) with this model.
      @returns(False when there is none to go on from) }
    function ReadPartial(const AParts: TWhisperAudioPartArray; out AResult: TWhisperTranscription;
      out ADone: Integer; out ALanguage: string; out ASeconds: Double): Boolean;
    { Sends AText to OnLog. }
    procedure Log(const AText: string);
    { Sends APercent to OnProgress. }
    procedure Progress(APercent: Double);
    { Sends ASeconds to OnAudioLength. }
    procedure AudioLength(ASeconds: Double);
    { Sends AText to OnStatus. }
    procedure Status(const AText: string);
    { A segment was transcribed: shown as the status, so the window shows
      the words as they come. }
    procedure RunSegment(Sender: TObject; const ASegment: TWhisperSegment);
    { whisper.cpp's progress through the part being transcribed. }
    procedure RunProgress(Sender: TObject; AProgress: Integer);
    { FFmpeg: from PATH / the program's folder, else from whisper.cpp's
      library folder (TWhisper's redistributable_bin). }
    function OpenFFmpeg: TFFmpegLibrary;
    { The transcript in FJsonFile when it was made from these files. }
    function ReadSaved(const AParts: TWhisperAudioPartArray; out AResult: TWhisperTranscription;
      out ASavedParts: TWhisperAudioPartArray): Boolean;
    { Logs the alignment's figures with what each means, a verdict, and
      the longest stretches worth a listen (ASplit: the aligner's words,
      AAligned their times, ARegions from WhisperAlignRegions). Front and
      back matter - not spoken before the first or after the last word
      read - is counted but not listed. }
    procedure LogResults(const AStats: TWhisperAlignStats; AHeard: Integer; const ASplit: TWhisperStringArray;
      const AAligned: TWhisperAlignedWordArray; const ARegions: TWhisperAlignRegionArray);
    { Takes the silence off the word edges of a transcript saved before
      that was done (TWhisper zip 28), part by part from the audio. }
    procedure TrimSaved(var AResult: TWhisperTranscription; AAudio: TWhisperAudioSet);
    { Saves AResult as FJsonFile, marked as having trimmed word edges, with
      the model that made it (file name) and when (AMade, 'yyyy-mm-dd
      hh:nn'): a later run reuses it only with the same model. }
    procedure SaveTranscript(const AResult: TWhisperTranscription; const AParts: TWhisperAudioPartArray;
      const AModel, AMade: string);
    { Transcribes every part of AAudio into one transcription (the joined
      time line), as WhisperConsole does: clean, second pass over gaps. }
    function Transcribe(AAudio: TWhisperAudioSet): TWhisperTranscription;
    { Transcribes the parts of AAudio from index ADone on, up to PartsAtOnce
      of them at once, each thread with the model loaded for itself: AModel
      (loaded, AFreeBefore bytes free on the device before that) for the
      first, others loaded with ACP while there is room. AParams: the
      settings, with a language. AResult has the parts before ADone and gets
      the others in their order; those joined are kept as FPartialFile
      (ARunStarted: when this run began).
      @returns(how many parts AResult has)
      @raises(EWhisperError when a part was not transcribed) }
    function TranscribeAtOnce(AAudio: TWhisperAudioSet; AModel: TWhisperModel; const ACP: TWhisperContextParams;
      AFreeBefore: UInt64; AParams: TWhisperParams; ADone: Integer; ARunStarted: TDateTime;
      var AResult: TWhisperTranscription): Integer;
    { The style's rules over the aligner's result (ApplyBookStyle), said in
      the log. With bsBook nothing is changed; the log says so when the book
      reads like a play.
      @param(ABook  the book)
      @param(ASplit  the aligner's book words)
      @param(AWordOf  the book's word each of them is of)
      @param(AWords  the transcript)
      @param(AAligned  the aligner's result, changed here)
      @param(AStats  its figures, kept in step)
      @param(AShown  AAligned for the figures, the longest stretches and the
        differences: a name or direction nobody read is none of them)
      @param(AShownStats  AStats for the figures, without them)
      @param(AMarks  what each word of the book is (empty with bsBook))
      @param(AFacts  who speaks in it) }
    procedure StyleWords(ABook: TEpubBook; const ASplit: TWhisperStringArray; const AWordOf: TWhisperIndexArray;
      const AWords: TWhisperWordArray; var AAligned: TWhisperAlignedWordArray; var AStats: TWhisperAlignStats;
      out AShown: TWhisperAlignedWordArray; out AShownStats: TWhisperAlignStats; out AMarks: TScriptMarks;
      out AFacts: TScriptFacts);
    { Who speaks when, into the book (TEpubWriter.AddSpeech) and the log.
      @param(AWriter  the book being written; its audio files are added)
      @param(AMarks  StyleWords')
      @param(AFacts  StyleWords')
      @param(ANumbers  the book's word of each word given to the aligner)
      @param(ATimes  their times)
      @param(AJoined  how each got its time) }
    procedure WriteScript(AWriter: TEpubWriter; const AMarks: TScriptMarks; const AFacts: TScriptFacts;
      const ANumbers: TWhisperIndexArray; const ATimes: TWhisperFileTimeArray;
      const AJoined: TWhisperAlignedWordArray);
    { TranscribeAtOnce: ends the runs of all its threads. }
    procedure CancelParts;
    { A benchmark's score (Summary's Bench* fields): the book words
      (AAligned, the aligner's) timed inside the chapter material of
      AParts - each part without its first and last BENCH_EDGE_SECONDS -
      and how many of them were heard exactly or nearly. }
    procedure ScoreBenchmark(const AAligned: TWhisperAlignedWordArray; const AParts: TWhisperAudioPartArray);
    { Where the text and the narration disagree - another edition, the
      wrong recording (owner, 2026-12-01: "I want to find out where the
      text disagrees with the audio. If there is inserted audio then of
      course exact printed text will be unavailable but Whisper's
      transcription will provide a hopefully fairly accurate version of
      what is missing"): between two words heard as the book has them, the
      book's words not read, the words heard that are not in the book
      (Whisper's), or both. Written to FOutFile + DIFF_SUFFIX, counted in
      the log. ASplit: the aligner's book words, AAligned their times,
      AWords the transcript, AParts the audio's parts. }
    procedure WriteDifferences(const ASplit: TWhisperStringArray; const AAligned: TWhisperAlignedWordArray;
      const AWords: TWhisperWordArray; const AParts: TWhisperAudioPartArray);
  protected
    { The build. }
    procedure Execute; override;
  public
    { A build of ABookFile with AAudioFiles into AOutFile (not started:
      call Start); AForceLanguage ('' = the book's) overrides the book's
      language tag. }
    constructor Create(const ABookFile: string; AAudioFiles: TStrings; const AModelFile, ADevice,
      AOutFile: string; AChapters, AReuse: Boolean; const AForceLanguage: string);
    { Frees the file list. }
    destructor Destroy; override;
    { Stops the build: the transcription at its next check, the rest
      between steps. }
    procedure Cancel;
    { Receives the messages. }
    property OnLog: TProc<string> read FOnLog write FOnLog;
    { Receives the progress. }
    property OnProgress: TProc<Double> read FOnProgress write FOnProgress;
    { Receives the length of the audio (the transcription's 5 - 90 % of
      progress cover it evenly). }
    property OnAudioLength: TProc<Double> read FOnAudioLength write FOnAudioLength;
    { Receives what is being done now. }
    property OnStatus: TProc<string> read FOnStatus write FOnStatus;
    { The build's figures (complete once it has ended). }
    property Summary: TBuildSummary read FSummary;
    { True when the book was written: every step ran to its end (False
      while it runs, and after a failure or Cancel). }
    property Succeeded: Boolean read FSucceeded;
    { The cover chosen ('' automatic, 'book', 'audio', a picture's path):
      set before Start. }
    property CoverChoice: string read FCoverChoice write FCoverChoice;
    { The style the book is built in (uBookStyle; bsBook, the default: as
      every book was before there were styles): set before Start. }
    property Style: TBookStyle read FStyle write FStyle;
    { Set before Start: a benchmark's build (Benchmark Lite / Full). No
      saved or part-way transcript is read or kept (every benchmark
      transcribes all of its audio), and each part long enough is
      transcribed in three pieces - its first BENCH_EDGE_SECONDS, the
      chapter material, its last BENCH_EDGE_SECONDS - of which only the
      middle one is timed and scored (the standing rule: a LibriVox
      section's spoken notices are never measured). The book written is
      a whole one, every piece timed in it. }
    property Benchmark: Boolean read FBenchmark write FBenchmark;
    { Set before Start: how many parts of the book are transcribed at once
      (1, the default: one after another, as always). Each needs the model's
      memory again; no more are loaded than fit. A benchmark, and a book
      whose language Whisper must find first, go one after another. }
    property PartsAtOnce: Integer read FAtOnce write FAtOnce;
    { A benchmark's clock as it runs (any thread): the timed pieces'
      transcription so far, s - the score's own measure, which it equals
      once the transcription has ended (Summary.BenchSeconds). }
    function BenchElapsed: Double;
  end;

const
  { The prompt given to every 30 s window: punctuated and capitalised, so
    the transcript is too. TWhisper's recommended settings for books
    (its CLAUDE.md; WhisperConsole --no-context --carry-prompt --prompt):
    with DTW word times flash attention is off, and large-v3-turbo with
    flash attention off and the previous text as context falls into
    loops and lower-case run-on text - slowly (the builder's first runs:
    5.8x and 16x instead of ~80x, no capitals, no punctuation). }
  BOOK_PROMPT = 'Once upon a time, there was a story. It was read aloud.';

var
  { Open while builds may run; reset by the window while the system goes
    to sleep (Steam's Game Mode - TfrmBuilder.tmSleepTimer). }
  GSleepGate: TEvent;
  { 1 while a build waits at GSleepGate. }
  GBuildPaused: Integer;
  { The Covers folder (TfrmBuilder.FCoverFolder, set before each build):
    the build looks for the book's cover there. }
  GCoverFolder: string;
  { The device "Default" means ('' = whisper.cpp's own choice): set when
    ROCm devices are left out (RocmUnusable) - whisper.cpp would still
    take ROCm0, the first GPU of ggml's list. A build given '' uses it. }
  GDefaultDevice: string;

{ The diagnostic switches that are on, in words for the logs
  ('--no-fallback, --no-dtw'; '' = none: builds are normal builds).
  @returns(the switches) }
function BuildDiagnostics: string;

{ Where the settings live: the EpubUnum settings folder shared with
  EpubReader (uEpubUnum) - Windows %APPDATA%\EpubUnum\EpubBuilder.ini,
  macOS ~/Library/Application Support/EpubUnum/EpubBuilder.ini, Linux
  $XDG_CONFIG_HOME (else ~/.config)/EpubUnum/EpubBuilder.ini.
  @returns(the file) }
function SettingsFile: string;

{ The EPUB to build from for the book ABookFile: the file itself for an
  EPUB; for a MOBI (owner, 2026-11-20) an EPUB 3 converted from it, kept
  in the settings' Converted folder and made again when the MOBI is newer.
  Raises for a MOBI that cannot be read (DRM, ...).
  @param(ABookFile  the book chosen)
  @param(ANote  what was done, for the log ('' for an EPUB))
  @returns(the EPUB's path) }
function BookAsEpub(const ABookFile: string; out ANote: string): string;

{ The transcript file kept for AOutFile.
  @returns(the file) }
function TranscriptFileOf(const AOutFile: string): string;

implementation

uses
  System.Math, System.StrUtils, System.DateUtils, System.IOUtils, System.Character, System.Generics.Collections,
  Epub.Zip, Epub.Layout, Epub.Mobi,
  Whisper.Audio,
  uDebugLog, uVersion, uMachine, uEpubUnum, uCovers, uBuildBase;

const
  { Diagnostic switch (command line; Steam: the launch options): builds
    run without whisper.cpp's temperature fallback - a 30 s window whose
    text fails the entropy or probability check is NOT decoded again at a
    higher temperature. To measure what the fallback costs. }
  DIAG_NO_FALLBACK = '--no-fallback';
  { Environment variable with the meaning of DIAG_NO_FALLBACK (any value). }
  DIAG_NO_FALLBACK_ENV = 'EPUBUNUM_NO_FALLBACK';
  { Diagnostic switch: builds load the model without DTW, so word times
    come from whisper.cpp's token time stamps. To measure what DTW costs. }
  DIAG_NO_DTW = '--no-dtw';
  { Environment variable with the meaning of DIAG_NO_DTW (any value). }
  DIAG_NO_DTW_ENV = 'EPUBUNUM_NO_DTW';
  { The same prompt in the languages it is written for (BookPrompt): an
    English prompt in every window of a German reading would pull the
    transcript towards English. ASCII source: accented letters as
    character codes. }
  BOOK_PROMPTS: array[0..5, 0..1] of string = (
    ('en', BOOK_PROMPT),
    ('de', 'Es war einmal eine Geschichte. Sie wurde vorgelesen.'),
    ('fr', 'Il '#$E9'tait une fois une histoire. Elle '#$E9'tait lue '#$E0' voix haute.'),
    ('es', 'Hab'#$ED'a una vez una historia. Se le'#$ED'a en voz alta.'),
    ('it', 'C''era una volta una storia. Veniva letta ad alta voce.'),
    ('nl', 'Er was eens een verhaal. Het werd voorgelezen.'));
  { Marks a saved transcript whose word edges were trimmed of silence
    (TrimWords); one without it is trimmed once when used - "trimmed", before
    zip 873, was WhisperTrimWordSilence alone. }
  TRIMMED_MARK = '"word_edges": "after pauses"';
  { Key of a saved transcript naming the model that made it (file name). }
  MODEL_KEY = 'builder_model';
  { Key of a saved transcript saying when it was made. }
  MADE_KEY = 'builder_made';
  { Shortest stretch of not-matched words listed in the results. }
  REGION_MIN_WORDS = 3;
  { Most stretches listed. }
  REGIONS_SHOWN = 10;
  { Words quoted from a stretch. }
  QUOTE_WORDS = 10;
  { Kept beside the output: '<output name>.transcript.json'. }
  TRANSCRIPT_SUFFIX = '.transcript.json';
  { The transcription so far of a build stopped part way, beside the
    output; gone once the whole transcript is saved. }
  PARTIAL_SUFFIX = '.transcript-partial.json';
  { Key of the partial transcript: the parts in it. }
  PARTS_DONE_KEY = 'builder_parts_done';
  { Key of the partial transcript: the language heard. }
  LANGUAGE_KEY = 'builder_language';
  { Key of the partial transcript: the time its parts took, s. }
  SECONDS_KEY = 'builder_seconds';

{ A diagnostic switch is on: ASwitch is on the command line, or the
  environment variable AEnv has a value.
  @param(ASwitch  the command-line switch, with its dashes)
  @param(AEnv     the environment variable)
  @returns(the answer) }
function DiagSwitch(const ASwitch, AEnv: string): Boolean;
var
  I: Integer;
begin
  Result := Trim(GetEnvironmentVariable(AEnv)) <> '';
  for I := 1 to ParamCount do
    if SameText(ParamStr(I), ASwitch) then
      Result := True;
end;

function BuildDiagnostics: string;
begin
  Result := '';
  if DiagSwitch(DIAG_NO_FALLBACK, DIAG_NO_FALLBACK_ENV) then
    Result := DIAG_NO_FALLBACK;
  if DiagSwitch(DIAG_NO_DTW, DIAG_NO_DTW_ENV) then
    Result := Result + IfThen(Result = '', '', ', ') + DIAG_NO_DTW;
end;

function SettingsFile: string;
begin
  // the folder shared with EpubReader (uEpubUnum; owner, 2026-11-20)
  Result := TPath.Combine(EpubUnumConfigFolder, 'EpubBuilder.ini');
end;

function BookAsEpub(const ABookFile: string; out ANote: string): string;
var
  Folder, Temp: string;
  Info: TMobiInfo;
  Src, Made: TDateTime;
begin
  ANote := '';
  Result := ABookFile;
  if SameText(ExtractFileExt(ABookFile), '.epub') or not MobiIsMobi(ABookFile) then
    Exit;
  Folder := TPath.Combine(ExtractFilePath(SettingsFile), 'Converted');
  ForceDirectories(Folder);
  Result := TPath.Combine(Folder, ChangeFileExt(ExtractFileName(ABookFile), '') + '.epub');
  if FileAge(ABookFile, Src) and FileAge(Result, Made) and (Made >= Src) then
  begin
    ANote := 'MOBI: converted to EPUB 3 before - ' + Result;
    Exit;
  end;
  // written whole, then put in place
  Temp := Result + '.new';
  MobiToEpub(ABookFile, Temp, Info);
  if FileExists(Result) then
    TFile.Delete(Result);
  TFile.Move(Temp, Result);
  ANote := 'MOBI converted to EPUB 3: ' + MobiInfoText(Info) + ' - ' + Result;
end;

{ The language of a book's dc:language ('en-US' -> 'en'), lower case;
  '' when it has none. }
function PrimaryLanguage(const ATag: string): string;
var
  P: Integer;
begin
  Result := LowerCase(Trim(ATag));
  P := Pos('-', Result);
  if P = 0 then
    P := Pos('_', Result);
  if P > 0 then
    Result := Copy(Result, 1, P - 1);
end;

{ The prompt for a book in language ALanguage ('de'); '' when there is
  none for it (then no prompt: each window still on its own, so no loops,
  but the text may lose capitals and punctuation - the aligner ignores
  both). An unknown language ('') gets the English one. }
function BookPrompt(const ALanguage: string): string;
var
  I: Integer;
begin
  if ALanguage = '' then
    Exit(BOOK_PROMPT);
  for I := 0 to High(BOOK_PROMPTS) do
    if BOOK_PROMPTS[I, 0] = ALanguage then
      Exit(BOOK_PROMPTS[I, 1]);
  Result := '';
end;

{ AText as the inside of a JSON string ('\' and '"' escaped). }
function JsonText(const AText: string): string;
begin
  Result := StringReplace(AText, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '\"', [rfReplaceAll]);
end;

{ The string value of key AKey near the start of a saved transcript
  (the builder's own keys come first; '' when not there). }
function SavedKey(const AJson, AKey: string): string;
var
  Head: string;
  P, E: Integer;
begin
  Result := '';
  Head := Copy(AJson, 1, 2000);
  P := Pos('"' + AKey + '": "', Head);
  if P = 0 then
    Exit;
  P := P + Length(AKey) + 5;
  E := P;
  while (E <= Length(Head)) and (Head[E] <> '"') do
  begin
    if Head[E] = '\' then
      Inc(E);
    Inc(E);
  end;
  Result := StringReplace(StringReplace(Copy(Head, P, E - P), '\"', '"', [rfReplaceAll]), '\\', '\',
    [rfReplaceAll]);
end;

function TranscriptFileOf(const AOutFile: string): string;
begin
  Result := ChangeFileExt(AOutFile, '') + TRANSCRIPT_SUFFIX;
end;

{ The partial transcript kept for AOutFile while it is built. }
function PartialFileOf(const AOutFile: string): string;
begin
  Result := ChangeFileExt(AOutFile, '') + PARTIAL_SUFFIX;
end;

{ WhisperTrimWordSilence, and then the words that begin AFTER A PAUSE but
  were given the end of the word before it too: "In" lit while "Tie on" was
  still said, and through the pause (zip 873). Such a word is some hundredths
  of a second of sound, quiet, and the rest: it begins where the quiet ends.
  Told against another aligner (wav2vec2, five picture books, 308 such
  words): 2 % began within 0.15 s of where it had them, 88 % after.
  @param(AResult  the words, their times in ASamples)
  @param(ASamples  the sound) }
procedure TrimWords(var AResult: TWhisperTranscription; const ASamples: TWhisperSamples);
const
  { Samples per frame (10 ms = one tick). }
  FRAME = WHISPER_SAMPLE_RATE div WHISPER_TICKS_PER_SECOND;
  { Quiet: below this share of the 90th percentile of the frame levels (as
    WhisperTrimWordSilence). }
  QUIET_SHARE = 0.08;
  { The shortest pause, frames: a "p" or "t" within a word is quiet for less. }
  PAUSE_LEAST = 15;
  { The most sound before it that is the word before's, frames. }
  TAIL_MOST = 25;
  { The least after it that is a word, frames. }
  WORD_LEAST = 6;
  { Kept before the first loud frame, frames. }
  LEAD = 2;
var
  Levels, Sorted: TArray<Single>;
  Sum, Threshold: Double;
  I, J, K, N, F0, F1, Run, Best, BestAt: Integer;
begin
  WhisperTrimWordSilence(AResult, ASamples);
  N := Length(ASamples) div FRAME;
  if (N = 0) or (Length(AResult.Words) = 0) then
    Exit;
  SetLength(Levels, N);
  for I := 0 to N - 1 do
  begin
    Sum := 0;
    for J := I * FRAME to I * FRAME + FRAME - 1 do
      Sum := Sum + Sqr(ASamples[J]);
    Levels[I] := Sqrt(Sum / FRAME);
  end;
  Sorted := Copy(Levels, 0, N);
  TArray.Sort<Single>(Sorted);
  Threshold := QUIET_SHARE * Sorted[(Int64(N) * 9) div 10];
  for K := 0 to High(AResult.Words) do
  begin
    if (AResult.Words[K].T0 < 0) or (AResult.Words[K].T1 > N) then
      Continue;
    F0 := Integer(AResult.Words[K].T0);
    F1 := Integer(AResult.Words[K].T1);
    // the longest quiet in it
    Run := 0;
    Best := 0;
    BestAt := F0;
    for I := F0 to F1 - 1 do
      if Levels[I] < Threshold then
      begin
        Inc(Run);
        if Run > Best then
        begin
          Best := Run;
          BestAt := I - Run + 1;
        end;
      end
      else
        Run := 0;
    if (Best >= PAUSE_LEAST) and (BestAt - F0 <= TAIL_MOST) and (F1 - (BestAt + Best) >= WORD_LEAST) then
      AResult.Words[K].T0 := BestAt + Best - LEAD;
  end;
end;

{ The book's own words among ABook's: those between Project Gutenberg's
  notices, which are no part of the book and never read aloud. The
  recording's opening ("LibriVox recordings are in the public domain ...
  visit librivox.org") was matched with the notice's ("... www.gutenberg.org")
  and that lit. Told by the lines every one of its books has: "*** START OF
  THE PROJECT GUTENBERG EBOOK title ***" and "*** END OF ...".
  @param(AFirst the first word's index)
  @param(ALast the last one's)
  @returns(True when either line was found) }
function OwnWords(ABook: TEpubBook; out AFirst, ALast: Integer): Boolean;
const
  { Words of the title in such a line, at most. }
  TITLE_MOST = 80;

  { Whether AWord ("START" or "END") at AI begins the line. }
  function LineAt(AI: Integer; const AWord: string): Boolean;
  const
    // (THE or THIS stands between the second and the third)
    REST: array[0..2] of string = ('PROJECT', 'GUTENBERG', 'EBOOK');
  var
    K: Integer;
  begin
    if (AI + 5 >= ABook.WordCount) or not EndsText(AWord, ABook.Words[AI].Text) or
      not SameText(ABook.Words[AI + 1].Text, 'OF') then
      Exit(False);
    for K := 0 to High(REST) do
      if not SameText(ABook.Words[AI + 3 + K].Text, REST[K]) then
        Exit(False);
    Result := True;
  end;

var
  I, K: Integer;
begin
  AFirst := 0;
  ALast := ABook.WordCount - 1;
  Result := False;
  for I := 0 to ABook.WordCount - 1 do
    if LineAt(I, 'START') then
    begin
      Result := True;
      AFirst := I + 6;
      for K := AFirst to Min(AFirst + TITLE_MOST, ABook.WordCount - 1) do
        if EndsStr('***', ABook.Words[K].Text) then
        begin
          AFirst := K + 1;
          Break;
        end;
      Break;
    end;
  for I := ABook.WordCount - 1 downto AFirst do
    if LineAt(I, 'END') then
    begin
      Result := True;
      ALast := I - 1;
      // the asterisks before it
      if (ALast >= AFirst) and (ABook.Words[ALast].Text = '***') then
        Dec(ALast);
      Break;
    end;
  // nothing between them: no such book - all of it, then
  if ALast < AFirst then
  begin
    AFirst := 0;
    ALast := ABook.WordCount - 1;
    Result := False;
  end;
end;

{ FRONT AND BACK MATTER NOBODY READ (zip 874). The aligner gives a run of book
  words that were not heard the time between the heard words on both sides of
  it, when they could have been read in that time. It does not ask WHAT was
  said then: a title page lit while LibriVox's address was read out, a page
  about the author during the closing credits. Near either end of the book such
  a run is taken for not spoken when words were heard in its place and sound
  nothing like it. Words the recogniser only dropped stay as they are: nothing
  was heard in their place.
  Two or three words paired in the middle of it are chance, and so are a few
  beside it that are cut off from the rest of what was read ("London" on
  "look at"): judged as one stretch, and they go with it.
  @param(ASplit the aligner's book words)
  @param(AWords the transcript's)
  @param(AAligned the aligner's result, changed here)
  @param(AStats its figures, kept in step)
  @returns(the number of words taken for not spoken) }
function UnreadEdges(const ASplit: TWhisperStringArray; const AWords: TWhisperWordArray;
  var AAligned: TWhisperAlignedWordArray; var AStats: TWhisperAlignStats): Integer;
const
  { Words from the book's first and last this is for, and never more than a
    quarter of the book at each end. }
  EDGE_WORDS = 1000;
  { Words not heard in such a stretch, at least. }
  RUN_LEAST = 8;
  { Paired words in a row that do not end it, at most. }
  ISLAND_MOST = 3;
  { Letters heard in its place, at least, ... }
  HEARD_LEAST = 20;
  { ... and as a share of its own. }
  HEARD_SHARE = 0.3;
  { Likeness (1 = the same letters) under which the two are different texts.
    8 words of one book against 8 of another: 0.19 in the middle, 0.38 at
    most of 1500; misheard words: 0.55 and up. }
  ALIKE = 0.4;
  { Letters of each that are compared, at most. }
  LETTERS_MOST = 1500;
  { Paired words beside such a run that go with it, at most (the aligner's
    MAX_ISOLATED_PAIRS) ... }
  CHANCE_MOST = 8;
  { ... and the words heard that no book word has, that cut them off. }
  CUT_LEAST = 5;

  { The letters and digits of AText, in lower case. }
  function LettersOf(const AText: string): string;
  var
    C: Char;
    N: Integer;
  begin
    SetLength(Result, Length(AText));
    N := 0;
    for C in AText do
      if C.IsLetterOrDigit then
      begin
        Inc(N);
        Result[N] := C.ToLower;
      end;
    SetLength(Result, Min(N, LETTERS_MOST));
  end;

  { How alike two texts are, 0 .. 1: by the letters to change, add or take
    out to make one of the other. }
  function Likeness(const A, B: string): Double;
  var
    Prev, Cur, Swap: TArray<Integer>;
    I, J, Best: Integer;
  begin
    SetLength(Prev, Length(B) + 1);
    SetLength(Cur, Length(B) + 1);
    for J := 0 to Length(B) do
      Prev[J] := J;
    for I := 1 to Length(A) do
    begin
      Cur[0] := I;
      for J := 1 to Length(B) do
      begin
        Best := Prev[J - 1];
        if A[I] <> B[J] then
          Inc(Best);
        Cur[J] := Min(Best, Min(Prev[J], Cur[J - 1]) + 1);
      end;
      Swap := Prev;
      Prev := Cur;
      Cur := Swap;
    end;
    Result := 1 - Prev[Length(B)] / Max(1, Max(Length(A), Length(B)));
  end;

  { Words AFrom to ATo were not spoken. }
  procedure TakeOut(AFrom, ATo: Integer);
  var
    K: Integer;
  begin
    for K := AFrom to ATo do
    begin
      case AAligned[K].Match of
        wamExact: Dec(AStats.Exact);
        wamSimilar: Dec(AStats.Similar);
        wamInterpolated: Dec(AStats.Interpolated);
      end;
      if AAligned[K].Match in [wamExact, wamSimilar, wamInterpolated] then
      begin
        AAligned[K].Match := wamNotSpoken;
        Inc(AStats.NotSpoken);
        Inc(Result);
      end;
      AAligned[K].T0 := -1;
      AAligned[K].T1 := -1;
      AAligned[K].WordIndex := -1;
    end;
  end;

  { The words paired next to a run taken out, from AI on in the direction of
    AStep: taken out too when they are few and cut off on their other side. }
  procedure TakeChance(AI, AStep: Integer);
  var
    K, Last, Paired, Skipped: Integer;
  begin
    K := AI;
    Last := -1;
    Paired := 0;
    while (K >= 0) and (K <= High(AAligned)) do
    begin
      if AAligned[K].Match in [wamNotSpoken, wamNotHeard, wamMoved] then
        Break;
      if AAligned[K].WordIndex >= 0 then
      begin
        if Last >= 0 then
        begin
          Skipped := Abs(AAligned[K].WordIndex - Last) - 1;
          if Skipped >= CUT_LEAST then
            Break;
        end;
        Last := AAligned[K].WordIndex;
        Inc(Paired);
        if Paired > CHANCE_MOST then
          Exit;
      end;
      Inc(K, AStep);
    end;
    // the book's first and last words cut nothing off: a title, "The End"
    if (Last < 0) or (K < 0) or (K > High(AAligned)) then
      Exit;
    if AStep > 0 then
      TakeOut(AI, K - 1)
    else
      TakeOut(K + 1, AI);
  end;

var
  I, J, K, N, Last, Run, Left, Right, Edge: Integer;
  Text, Heard: string;
  Paired: TArray<Boolean>;
begin
  Result := 0;
  Edge := Min(EDGE_WORDS, Length(AAligned) div 4);
  I := 0;
  while I <= High(AAligned) do
  begin
    if AAligned[I].Match <> wamInterpolated then
    begin
      Inc(I);
      Continue;
    end;
    // the stretch is I .. Last: words not heard, and islands of paired ones
    J := I;
    Last := I;
    Run := 0;
    N := 0;
    while (J <= High(AAligned)) and (N <= ISLAND_MOST) and
      (AAligned[J].Match in [wamInterpolated, wamExact, wamSimilar, wamNone]) do
    begin
      if AAligned[J].Match = wamInterpolated then
      begin
        Inc(Run);
        Last := J;
        N := 0;
      end
      else if AAligned[J].Match <> wamNone then
        Inc(N);
      Inc(J);
    end;
    // the words heard on both sides of it
    Left := I - 1;
    while (Left >= 0) and (AAligned[Left].Match = wamNone) do
      Dec(Left);
    Right := Last + 1;
    while (Right <= High(AAligned)) and (AAligned[Right].Match = wamNone) do
      Inc(Right);
    if (Run >= RUN_LEAST) and ((Last < Edge) or (I >= Length(AAligned) - Edge)) and (Left >= 0) and
      (Right <= High(AAligned)) and (AAligned[Left].Match in [wamExact, wamSimilar]) and
      (AAligned[Right].Match in [wamExact, wamSimilar]) and
      (AAligned[Right].WordIndex > AAligned[Left].WordIndex) then
    begin
      // what found no partner, on both sides
      Paired := nil;
      SetLength(Paired, AAligned[Right].WordIndex - AAligned[Left].WordIndex);
      Text := '';
      for K := I to Last do
        if AAligned[K].Match = wamInterpolated then
          Text := Text + ASplit[K]
        else if (AAligned[K].WordIndex > AAligned[Left].WordIndex) and
          (AAligned[K].WordIndex < AAligned[Right].WordIndex) then
          Paired[AAligned[K].WordIndex - AAligned[Left].WordIndex] := True;
      Heard := '';
      for K := 1 to High(Paired) do
        if not Paired[K] then
          Heard := Heard + AWords[AAligned[Left].WordIndex + K].Text;
      Text := LettersOf(Text);
      Heard := LettersOf(Heard);
      if (Length(Heard) >= HEARD_LEAST) and (Length(Heard) >= Length(Text) * HEARD_SHARE) and
        (Likeness(Text, Heard) < ALIKE) then
      begin
        TakeOut(I, Last);
        TakeChance(Left, -1);
        TakeChance(Right, 1);
      end;
    end;
    I := Last + 1;
  end;
end;

type
  { One of the threads of TBuildThread.TranscribeAtOnce: takes the next part
    nobody has, transcribes it as Transcribe does, until there is none. }
  TPartWorker = class(TThread)
  private
    { The build. }
    FOwner: TBuildThread;
    { This thread's model. }
    FModel: TWhisperModel;
    { FModel is freed with this thread. }
    FOwnsModel: Boolean;
    { This thread's copy of the settings. }
    FParams: TWhisperParams;
    { Its runs. }
    FRun: TWhisperRun;
    { Index of the part it is at. }
    FPart: Integer;
    { That part's length, s. }
    FSeconds: Double;
    { Waits while the system sleeps (TBuildThread.PausePoint counts it). }
    procedure RunSegment(Sender: TObject; const ASegment: TWhisperSegment);
    { How far the part is, for the build's progress. }
    procedure RunProgress(Sender: TObject; AProgress: Integer);
    { Transcribes part FPart into the owner's FPartTexts. }
    procedure OnePart;
  protected
    { Part after part. }
    procedure Execute; override;
  public
    { Not started. AModel is freed with it when AOwnsModel; AParams is
      copied, with AThreads of the processor's threads. }
    constructor Create(AOwner: TBuildThread; AModel: TWhisperModel; AOwnsModel: Boolean; AParams: TWhisperParams;
      AThreads: Integer);
    { Frees its run, settings and model (the thread has ended). }
    destructor Destroy; override;
  end;

{ TPartWorker }

constructor TPartWorker.Create(AOwner: TBuildThread; AModel: TWhisperModel; AOwnsModel: Boolean;
  AParams: TWhisperParams; AThreads: Integer);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FOwner := AOwner;
  FModel := AModel;
  FOwnsModel := AOwnsModel;
  FParams := TWhisperParams.Create;
  FParams.Assign(AParams);
  FParams.Threads := AThreads;
  FRun := TWhisperRun.Create(FModel, FParams);
  FRun.IncludeWords := True;
  FRun.OnSegment := RunSegment;
  FRun.OnProgress := RunProgress;
end;

destructor TPartWorker.Destroy;
begin
  // waits for the thread
  inherited;
  FRun.Free;
  FParams.Free;
  if FOwnsModel then
    FModel.Free;
end;

procedure TPartWorker.RunSegment(Sender: TObject; const ASegment: TWhisperSegment);
begin
  while not FOwner.Terminated and (GSleepGate.WaitFor(0) <> wrSignaled) do
    Sleep(250);
end;

procedure TPartWorker.RunProgress(Sender: TObject; AProgress: Integer);
begin
  FOwner.FPartsLock.Acquire;
  try
    FOwner.FPartHeard[FPart] := FSeconds * AProgress / 100;
  finally
    FOwner.FPartsLock.Release;
  end;
end;

procedure TPartWorker.OnePart;
var
  Samples: TWhisperSamples;
  Text: TWhisperTranscription;
  Started: TDateTime;
  Title: string;
  Count: Integer;
begin
  Count := Length(FOwner.FPartAudio.Parts);
  Title := FOwner.FPartAudio.Parts[FPart].Title;
  Started := Now;
  FOwner.FAudioLock.Acquire;
  try
    Samples := FOwner.FPartAudio.Read(FPart);
  finally
    FOwner.FAudioLock.Release;
  end;
  FSeconds := WhisperSamplesSeconds(Samples);
  Text := Default(TWhisperTranscription);
  if Length(Samples) > 0 then
  begin
    FOwner.Status(Format('Part %d of %d "%s": transcribing ...', [FPart + 1, Count, Title]));
    Text := FRun.Execute(Samples);
    if Text.Cancelled or FOwner.Terminated then
      Exit;
    if Text.ResultCode <> 0 then
      raise EWhisperError.CreateFmt('Part %d of %d "%s" was not transcribed: %s', [FPart + 1, Count, Title,
        Text.ErrorMessage]);
    // as Transcribe: loops and echoes out, the second pass, the words' edges
    WhisperCleanTranscription(Text, FParams.InitialPrompt);
    FRun.FillGaps(Samples, Text);
    // stopped in the second pass: not a whole part
    if FOwner.Terminated then
      Exit;
    TrimWords(Text, Samples);
  end;
  FOwner.FPartsLock.Acquire;
  try
    // another part's error stops the runs: this one may be cut short
    if FOwner.FPartError <> '' then
      Exit;
    FOwner.FPartTexts[FPart] := Text;
    FOwner.FPartHeard[FPart] := FSeconds;
    FOwner.FPartReady[FPart] := True;
  finally
    FOwner.FPartsLock.Release;
  end;
  FOwner.Log(Format('Part %d of %d "%s": %.0f s of audio, %d words, %.1f s', [FPart + 1, Count, Title, FSeconds,
    Length(Text.Words), MilliSecondsBetween(Now, Started) / 1000]));
end;

procedure TPartWorker.Execute;
var
  More: Boolean;
begin
  try
    repeat
      FOwner.FPartsLock.Acquire;
      try
        FPart := FOwner.FPartNext;
        More := not FOwner.Terminated and (FOwner.FPartError = '') and (FPart <= High(FOwner.FPartReady));
        if More then
          Inc(FOwner.FPartNext);
      finally
        FOwner.FPartsLock.Release;
      end;
      if More then
        OnePart;
    until not More;
  except
    on E: Exception do
    begin
      FOwner.FPartsLock.Acquire;
      try
        if FOwner.FPartError = '' then
          FOwner.FPartError := E.Message;
      finally
        FOwner.FPartsLock.Release;
      end;
      FOwner.CancelParts;
    end;
  end;
end;

{ TBuildThread }

constructor TBuildThread.Create(const ABookFile: string; AAudioFiles: TStrings; const AModelFile, ADevice,
  AOutFile: string; AChapters, AReuse: Boolean; const AForceLanguage: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FBookFile := ABookFile;
  FAudioFiles := TStringList.Create;
  FAudioFiles.Assign(AAudioFiles);
  FModelFile := AModelFile;
  FDevice := ADevice;
  // "Default" when ROCm is left out: the first other GPU, not whisper.cpp's
  // ROCm0 (queued jobs of before included)
  if FDevice = '' then
    FDevice := GDefaultDevice;
  FOutFile := AOutFile;
  FJsonFile := TranscriptFileOf(AOutFile);
  FPartialFile := PartialFileOf(AOutFile);
  FChapters := AChapters;
  FReuse := AReuse;
  FForceLanguage := AForceLanguage;
  FAtOnce := 1;
  FPartsLock := TCriticalSection.Create;
  FAudioLock := TCriticalSection.Create;
  // a diagnostic build always transcribes: a saved transcript has no speed
  FDiagnostic := BuildDiagnostics;
  if FDiagnostic <> '' then
    FReuse := False;
end;

destructor TBuildThread.Destroy;
begin
  // waits for the thread, which uses the others
  inherited;
  FAudioFiles.Free;
  FPartsLock.Free;
  FAudioLock.Free;
end;

procedure TBuildThread.CancelParts;
var
  I: Integer;
begin
  FPartsLock.Acquire;
  try
    for I := 0 to High(FPartWorkers) do
      TPartWorker(FPartWorkers[I]).FRun.Cancel;
  finally
    FPartsLock.Release;
  end;
end;

procedure TBuildThread.Cancel;
var
  R: TWhisperRun;
begin
  Terminate;
  R := FRun;
  if R <> nil then
    R.Cancel;
  CancelParts;
end;

procedure TBuildThread.PausePoint;
var
  T: TDateTime;
  S: Double;
begin
  // the window opens the gate: never wait on its thread
  if (GSleepGate.WaitFor(0) = wrSignaled) or (TThread.CurrentThread.ThreadID = MainThreadID) then
    Exit;
  T := Now;
  TInterlocked.Exchange(GBuildPaused, 1);
  try
    Log('Paused: the system is going to sleep (the build goes on when it wakes)');
    while not Terminated and (GSleepGate.WaitFor(250) <> wrSignaled) do
      ;
  finally
    TInterlocked.Exchange(GBuildPaused, 0);
  end;
  S := MilliSecondsBetween(Now, T) / 1000;
  FPausedSeconds := FPausedSeconds + S;
  Log(Format('Going on after the sleep (paused %s)', [WhisperTimeToStr(Round(S * 100))]));
end;

procedure TBuildThread.SavePartial(const AResult: TWhisperTranscription; const AParts: TWhisperAudioPartArray;
  ADone: Integer; const ALanguage: string; ASeconds: Double);
var
  Json, Keys: string;
  P: Integer;
begin
  try
    Json := WhisperTranscriptionToJson(AResult, AParts);
    Keys := sLineBreak + '  "' + MODEL_KEY + '": "' + JsonText(ExtractFileName(FModelFile)) + '",' +
      sLineBreak + '  "' + PARTS_DONE_KEY + '": "' + IntToStr(ADone) + '",' +
      sLineBreak + '  "' + LANGUAGE_KEY + '": "' + JsonText(ALanguage) + '",' +
      sLineBreak + '  "' + SECONDS_KEY + '": "' + FloatToStr(ASeconds, TFormatSettings.Invariant) + '",';
    P := Pos('{', Json);
    Insert(Keys, Json, P + 1);
    // written whole, then put in place: a stop while writing keeps the last
    WhisperSaveTextFile(FPartialFile + '.new', Json);
    if FileExists(FPartialFile) then
      TFile.Delete(FPartialFile);
    TFile.Move(FPartialFile + '.new', FPartialFile);
  except
    on E: Exception do
      Log('The transcription so far could not be kept (' + E.Message + ')');
  end;
end;

function TBuildThread.ReadPartial(const AParts: TWhisperAudioPartArray; out AResult: TWhisperTranscription;
  out ADone: Integer; out ALanguage: string; out ASeconds: Double): Boolean;
var
  Json, Model: string;
  Saved: TWhisperAudioPartArray;
  I: Integer;
begin
  Result := False;
  AResult := Default(TWhisperTranscription);
  ADone := 0;
  ALanguage := '';
  ASeconds := 0;
  if not FileExists(FPartialFile) then
    Exit;
  try
    Json := WhisperLoadTextFile(FPartialFile);
    Model := SavedKey(Json, MODEL_KEY);
    if not SameText(Model, ExtractFileName(FModelFile)) then
    begin
      Log(Format('A build stopped part way was made with %s, and %s is chosen: starting from the first part',
        [Model, ExtractFileName(FModelFile)]));
      Exit;
    end;
    ADone := StrToIntDef(SavedKey(Json, PARTS_DONE_KEY), 0);
    ALanguage := SavedKey(Json, LANGUAGE_KEY);
    ASeconds := StrToFloatDef(SavedKey(Json, SECONDS_KEY), 0, TFormatSettings.Invariant);
    AResult := WhisperTranscriptionFromJson(Json, Saved);
  except
    on E: Exception do
    begin
      Log(Format('A build stopped part way cannot be read (%s): starting from the first part', [E.Message]));
      Exit;
    end;
  end;
  if (ADone <= 0) or (ADone > Length(AParts)) or (Length(Saved) <> Length(AParts)) then
  begin
    Log('A build stopped part way was made from other audio: starting from the first part');
    Exit;
  end;
  for I := 0 to High(AParts) do
    if not SameFileName(Saved[I].FileName, AParts[I].FileName) or not SameValue(Saved[I].Start, AParts[I].Start,
      0.01) then
    begin
      Log('A build stopped part way was made from other audio: starting from the first part');
      Exit;
    end;
  Result := True;
end;

procedure TBuildThread.Log(const AText: string);
var
  P: TProc<string>;
begin
  DebugLog(AText);
  P := FOnLog;
  if Assigned(P) then
    TThread.Queue(nil,
      procedure
      begin
        P(AText);
      end);
end;

procedure TBuildThread.Progress(APercent: Double);
var
  P: TProc<Double>;
begin
  P := FOnProgress;
  if Assigned(P) then
    TThread.Queue(nil,
      procedure
      begin
        P(APercent);
      end);
end;

procedure TBuildThread.AudioLength(ASeconds: Double);
var
  P: TProc<Double>;
begin
  P := FOnAudioLength;
  if Assigned(P) then
    TThread.Queue(nil,
      procedure
      begin
        P(ASeconds);
      end);
end;

procedure TBuildThread.Status(const AText: string);
var
  P: TProc<string>;
begin
  DebugLog('status: ' + AText);
  P := FOnStatus;
  if Assigned(P) then
    TThread.Queue(nil,
      procedure
      begin
        P(AText);
      end);
end;

procedure TBuildThread.RunSegment(Sender: TObject; const ASegment: TWhisperSegment);
begin
  // between two 30 s windows: the graphics card is idle here
  PausePoint;
  Status(Format('Part %d of %d at %s: %s', [FPartNo, FPartCount,
    WhisperTimeToStr(ASegment.T0 + Round(FPartOffset * WHISPER_TICKS_PER_SECOND)), Trim(ASegment.Text)]));
end;

procedure TBuildThread.RunProgress(Sender: TObject; AProgress: Integer);
begin
  PausePoint;
  // the transcription is most of the work: 5 .. 90 %
  if FTotalSeconds > 0 then
    Progress(5 + 85 * (FDoneSeconds + FPartSeconds * AProgress / 100) / FTotalSeconds);
end;

function TBuildThread.OpenFFmpeg: TFFmpegLibrary;
begin
  // shared with the calibration (uCalibration)
  Result := OpenBuilderFFmpeg;
end;

function TBuildThread.ReadSaved(const AParts: TWhisperAudioPartArray; out AResult: TWhisperTranscription;
  out ASavedParts: TWhisperAudioPartArray): Boolean;
var
  I: Integer;
  Json: string;
begin
  Result := False;
  AResult := Default(TWhisperTranscription);
  ASavedParts := nil;
  FSavedModel := '';
  FSavedMade := '';
  if not FReuse then
    Exit;
  if not FileExists(FJsonFile) then
  begin
    Log('No saved transcript for this output (' + ExtractFileName(FJsonFile) + '): transcribing');
    Exit;
  end;
  try
    Json := WhisperLoadTextFile(FJsonFile);
    FSavedModel := SavedKey(Json, MODEL_KEY);
    FSavedMade := SavedKey(Json, MADE_KEY);
    // another model: a reason to transcribe again, so the old words are
    // not trusted (owner)
    if (FModelFile <> '') and (FSavedModel <> '') and
      not SameText(ExtractFileName(FSavedModel), ExtractFileName(FModelFile)) then
    begin
      Log(Format('The saved transcript was made with %s, and %s is chosen: transcribing again',
        [FSavedModel, ExtractFileName(FModelFile)]));
      Exit;
    end;
    AResult := WhisperTranscriptionFromJson(Json, ASavedParts);
  except
    on E: Exception do
    begin
      Log(Format('The saved transcript %s cannot be read (%s): transcribing again', [FJsonFile, E.Message]));
      Exit;
    end;
  end;
  // the same files cut into the same parts, or it belongs to other audio
  if Length(ASavedParts) <> Length(AParts) then
  begin
    Log('The saved transcript was made from other audio: transcribing again');
    Exit;
  end;
  for I := 0 to High(AParts) do
    if not SameFileName(ASavedParts[I].FileName, AParts[I].FileName) or
      not SameValue(ASavedParts[I].Start, AParts[I].Start, 0.01) then
    begin
      Log('The saved transcript was made from other audio: transcribing again');
      Exit;
    end;
  if Length(AResult.Words) = 0 then
    Exit;
  if FSavedModel = '' then
    Log(Format('USING THE SAVED TRANSCRIPT %s (%d words; made before the builder recorded the model and ' +
      'the date) - untick "Use a saved transcript" to transcribe again', [FJsonFile, Length(AResult.Words)]))
  else
    Log(Format('USING THE SAVED TRANSCRIPT %s (%d words), made %s with %s - untick "Use a saved ' +
      'transcript" to transcribe again', [FJsonFile, Length(AResult.Words), IfThen(FSavedMade = '',
      '(date not recorded)', FSavedMade), FSavedModel]));
  Result := True;
end;

procedure TBuildThread.TrimSaved(var AResult: TWhisperTranscription; AAudio: TWhisperAudioSet);
var
  I, K, First, N: Integer;
  Ofs, Next: Int64;
  Part: TWhisperTranscription;
  Samples: TWhisperSamples;
begin
  Log('The saved transcript is from before words began after the pause before them: moving them now, from the ' +
    'audio (once - it is saved again)');
  K := 0;
  for I := 0 to High(AAudio.Parts) do
  begin
    if Terminated then
      Exit;
    Status(Format('Trimming word edges: part %d of %d ...', [I + 1, Length(AAudio.Parts)]));
    Progress(5 + 85 * (I + 1) / Length(AAudio.Parts));
    Samples := AAudio.Read(I);
    Ofs := Round(AAudio.Parts[I].Offset * WHISPER_TICKS_PER_SECOND);
    if I < High(AAudio.Parts) then
      Next := Round(AAudio.Parts[I + 1].Offset * WHISPER_TICKS_PER_SECOND)
    else
      Next := High(Int64);
    // the words of this part (in time order), moved onto its own time line
    First := K;
    while (K <= High(AResult.Words)) and (AResult.Words[K].T0 < Next) do
      Inc(K);
    N := K - First;
    if N = 0 then
      Continue;
    Part := Default(TWhisperTranscription);
    Part.Words := Copy(AResult.Words, First, N);
    for N := 0 to High(Part.Words) do
    begin
      Dec(Part.Words[N].T0, Ofs);
      Dec(Part.Words[N].T1, Ofs);
    end;
    TrimWords(Part, Samples);
    for N := 0 to High(Part.Words) do
    begin
      AResult.Words[First + N].T0 := Part.Words[N].T0 + Ofs;
      AResult.Words[First + N].T1 := Part.Words[N].T1 + Ofs;
    end;
  end;
end;

procedure TBuildThread.SaveTranscript(const AResult: TWhisperTranscription; const AParts: TWhisperAudioPartArray;
  const AModel, AMade: string);
var
  Json, Keys: string;
  P: Integer;
begin
  Json := WhisperTranscriptionToJson(AResult, AParts);
  // keys of its own after the opening brace (the reader ignores keys it
  // does not know)
  Keys := sLineBreak + '  ' + TRIMMED_MARK + ',';
  if AModel <> '' then
    Keys := Keys + sLineBreak + '  "' + MODEL_KEY + '": "' + JsonText(AModel) + '",';
  if AMade <> '' then
    Keys := Keys + sLineBreak + '  "' + MADE_KEY + '": "' + JsonText(AMade) + '",';
  P := Pos('{', Json);
  Insert(Keys, Json, P + 1);
  WhisperSaveTextFile(FJsonFile, Json);
end;

procedure TBuildThread.LogTimings(AModel: TWhisperModel; const ANote: string);
var
  Lib: TWhisperLib;
begin
  Lib := TWhisperLib.Instance;
  if not Assigned(Lib.Flat.whisper_print_timings) then
    Exit;
  DebugLog(Format('timings: part %d of %d, %s (times and runs since the part began; fallbacks p / h since ' +
    'the model was loaded)', [FPartNo, FPartCount, ANote]));
  // through whisper.cpp's log: the "whisper.cpp: whisper_print_timings"
  // lines that follow in the debug log
  Lib.Flat.whisper_print_timings(AModel.Handle);
end;

function TBuildThread.TranscribeAtOnce(AAudio: TWhisperAudioSet; AModel: TWhisperModel;
  const ACP: TWhisperContextParams; AFreeBefore: UInt64; AParams: TWhisperParams; ADone: Integer;
  ARunStarted: TDateTime; var AResult: TWhisperTranscription): Integer;
const
  { Free memory asked for before the model is loaded again, times what the
    first took: a run needs some more than its model. }
  MEMORY_MARGIN = 1.5;
  { Between two looks at the threads, ms. }
  LOOK_MS = 50;
  { Looks between two reports of the progress. }
  LOOKS_PER_REPORT = 10;
var
  Count, Wanted, Threads, Looks, Before, I: Integer;
  Need: UInt64;
  Full, Ended: Boolean;
  Heard: Double;
  D: TWhisperDevice;
  Old: TArray<TThread>;

  { Starts a thread with AWith. }
  procedure StartWorker(AWith: TWhisperModel; AOwns: Boolean);
  var
    W: TPartWorker;
  begin
    W := TPartWorker.Create(Self, AWith, AOwns, AParams, Threads);
    FPartsLock.Acquire;
    try
      FPartWorkers := FPartWorkers + [TThread(W)];
    finally
      FPartsLock.Release;
    end;
    W.Start;
  end;

  { Loads the model once more and starts a thread with it, or finds that
    there is no room (Full). }
  procedure OneMore;
  var
    M: TWhisperModel;
  begin
    if (Need > 0) and BuilderFindDevice(FDevice, D) and (D.MemoryFree < Need * MEMORY_MARGIN) then
    begin
      Full := True;
      Log(Format('No room for more: %d parts at once, not %d (%.1f GB free, one more needs about %.1f)',
        [Length(FPartWorkers), Wanted, D.MemoryFree / (1024 * 1024 * 1024),
        Need * MEMORY_MARGIN / (1024 * 1024 * 1024)]));
      Exit;
    end;
    try
      M := TWhisperModel.Create(FModelFile, ACP);
    except
      on E: Exception do
      begin
        Full := True;
        Log(Format('%d parts at once, not %d: %s', [Length(FPartWorkers), Wanted, E.Message]));
        Exit;
      end;
    end;
    StartWorker(M, True);
  end;

begin
  Result := ADone;
  Count := Length(AAudio.Parts);
  Wanted := Min(FAtOnce, Count - ADone);
  Threads := Max(1, Min(AParams.Threads, TThread.ProcessorCount div Wanted));
  Need := 0;
  if (AFreeBefore > 0) and BuilderFindDevice(FDevice, D) and (D.DeviceType <> wdtCPU) and
    (D.MemoryFree < AFreeBefore) then
    Need := AFreeBefore - D.MemoryFree;
  FPartAudio := AAudio;
  FPartNext := ADone;
  FPartError := '';
  FPartTexts := nil;
  SetLength(FPartTexts, Count);
  FPartReady := nil;
  SetLength(FPartReady, Count);
  FPartHeard := nil;
  SetLength(FPartHeard, Count);
  for I := 0 to ADone - 1 do
    FPartHeard[I] := AAudio.Parts[I].Duration;
  Log(Format('%d parts of the book at once', [Wanted]));
  Full := False;
  Ended := False;
  Looks := 0;
  try
    StartWorker(AModel, False);
    repeat
      PausePoint;
      // the other models while the first works
      if not Full and not Terminated and (Length(FPartWorkers) < Wanted) and (FPartNext < Count) and
        (FPartError = '') then
        OneMore;
      // before the look at the parts: what a thread did last is seen
      Ended := True;
      for I := 0 to High(FPartWorkers) do
        Ended := Ended and FPartWorkers[I].Finished;
      Before := Result;
      Heard := 0;
      FPartsLock.Acquire;
      try
        while (Result < Count) and FPartReady[Result] do
        begin
          WhisperAppendTranscription(AResult, FPartTexts[Result], AAudio.Parts[Result].Offset);
          FPartTexts[Result] := Default(TWhisperTranscription);
          Inc(Result);
        end;
        for I := 0 to High(FPartHeard) do
          Heard := Heard + FPartHeard[I];
      finally
        FPartsLock.Release;
      end;
      if (Result > Before) and (FDiagnostic = '') then
        SavePartial(AResult, AAudio.Parts, Result, AParams.Language, FPriorSeconds +
          MilliSecondsBetween(Now, ARunStarted) / 1000 - FPausedSeconds);
      Inc(Looks);
      if (Looks mod LOOKS_PER_REPORT = 0) and (FTotalSeconds > 0) then
        Progress(5 + 85 * Min(1.0, Heard / FTotalSeconds));
      if not Ended then
        Sleep(LOOK_MS);
    until Ended;
    FSummary.AtOnce := Length(FPartWorkers);
  finally
    // an exception above: the threads must not outlive the audio
    if not Ended then
    begin
      FPartsLock.Acquire;
      try
        if FPartError = '' then
          FPartError := 'stopped';
      finally
        FPartsLock.Release;
      end;
      CancelParts;
    end;
    FPartsLock.Acquire;
    try
      Old := FPartWorkers;
      FPartWorkers := nil;
    finally
      FPartsLock.Release;
    end;
    for I := 0 to High(Old) do
    begin
      Old[I].WaitFor;
      Old[I].Free;
    end;
    FPartTexts := nil;
    FPartAudio := nil;
  end;
  if FPartError <> '' then
  begin
    if Result > 0 then
      Log(Format('Parts 1 - %d are kept (%s): building it again goes on from part %d', [Result,
        ExtractFileName(FPartialFile), Result + 1]));
    raise EWhisperError.Create(FPartError);
  end;
end;

function TBuildThread.Transcribe(AAudio: TWhisperAudioSet): TWhisperTranscription;
var
  D: TWhisperDevice;
  FreeBefore: UInt64;
  Lib: TWhisperLib;
  CP: TWhisperContextParams;
  Model: TWhisperModel;
  Params: TWhisperParams;
  Samples: TWhisperSamples;
  Part: TWhisperTranscription;
  I, Done, Kept, J, Edge, PartWords: Integer;
  Started, RunStarted, PieceStarted: TDateTime;
  Prompt, Heard: string;
  Paused, PiecePaused, PartSeconds: Double;
  // a part's pieces: sample indices, a piece from each to the next
  Pieces: TArray<Integer>;
  Piece: TWhisperSamples;
  Timed, Stop: Boolean;
begin
  Result := Default(TWhisperTranscription);
  RunStarted := Now;
  Lib := TWhisperLib.Instance;
  CP := Lib.DefaultContextParams;
  if not Lib.ContextParamsFor(FDevice, CP) then
    raise EWhisperError.CreateFmt('Device %s cannot be used', [FDevice]);
  if DiagSwitch(DIAG_NO_DTW, DIAG_NO_DTW_ENV) then
  begin
    // flash attention stays off as in a normal build (DTW turns it off):
    // only DTW differs, not the arithmetic of the attention
    CP.flash_attn := False;
    Log('DIAGNOSTIC ' + DIAG_NO_DTW + ': the model is loaded without DTW - word times come from token time ' +
      'stamps (less accurate), flash attention off as with DTW');
  end
  // word times by DTW: the alignment heads of this model
  else if not WhisperEnableDtw(FModelFile, CP) then
    Log('The model header cannot be read for DTW: word times come from token time stamps');
  Log(Format('Loading %s ...', [ExtractFileName(FModelFile)]));
  DebugLog(Format('model %s, device "%s", GPU %s', [FModelFile, FDevice, BoolToStr(CP.use_gpu, True)]));
  FSummary.AtOnce := 1;
  FreeBefore := 0;
  if (FAtOnce > 1) and BuilderFindDevice(FDevice, D) then
    FreeBefore := D.MemoryFree;
  Model := TWhisperModel.Create(FModelFile, CP);
  DebugLog('model loaded');
  Params := TWhisperParams.Create;
  try
    Log(Format('Model: %s on %s', [Model.Description, BuilderDeviceText(FDevice)]));
    // transcribe, never translate: the words must be the book's own
    Params.Translate := False;
    // the book's language when Whisper knows it (else Whisper detects it)
    if (FLanguage <> '') and (Lib.LanguageId(FLanguage) >= 0) then
      Params.Language := FLanguage;
    // each window on its own, with a punctuated prompt in that language
    Prompt := BookPrompt(FLanguage);
    Params.NoContext := True;
    Params.MaxTextContext := 0;
    Params.InitialPrompt := Prompt;
    Params.CarryInitialPrompt := Prompt <> '';
    if DiagSwitch(DIAG_NO_FALLBACK, DIAG_NO_FALLBACK_ENV) then
    begin
      // whisper.cpp: no increment = the first temperature only
      Params.TemperatureInc := 0;
      Log('DIAGNOSTIC ' + DIAG_NO_FALLBACK + ': no temperature fallback - a window whose text fails ' +
        'whisper.cpp''s checks is kept as first decoded, not decoded again');
    end;
    if Prompt <> '' then
      Log(Format('Transcribing in %s, each 30 s window on its own, with a punctuated prompt (TWhisper''s ' +
        'settings for books)', [Params.Language]))
    else
      Log(Format('Transcribing in %s, each 30 s window on its own; no prompt for this language yet, so the ' +
        'text may lack capitals and punctuation (the alignment does not need them)', [Params.Language]));
    DebugLog('starting the transcription');
    FRun := TWhisperRun.Create(Model, Params);
    try
      FRun.IncludeWords := True;
      FRun.OnProgress := RunProgress;
      FRun.OnSegment := RunSegment;
      FDoneSeconds := 0;
      FPartCount := Length(AAudio.Parts);
      // a build of this book stopped part way: on from the next part
      Done := 0;
      if (FDiagnostic = '') and not FBenchmark and ReadPartial(AAudio.Parts, Result, Done, Heard,
        FPriorSeconds) then
      begin
        if (Heard <> '') and SameText(Params.Language, WHISPER_LANGUAGE_AUTO) then
          Params.Language := Heard;
        for I := 0 to Done - 1 do
          FDoneSeconds := FDoneSeconds + AAudio.Parts[I].Duration;
        Log(Format('GOING ON FROM PART %d of %d: parts 1 - %d (%d words) were transcribed by a build that was ' +
          'stopped part way (kept in %s)', [Done + 1, FPartCount, Done, Length(Result.Words),
          ExtractFileName(FPartialFile)]));
      end;
      Kept := Done;
      if (FAtOnce > 1) and not FBenchmark and (Length(AAudio.Parts) - Done > 1) then
      begin
        if SameText(Params.Language, WHISPER_LANGUAGE_AUTO) then
          Log('One part after another: the book does not say its language, the first part tells')
        else
        begin
          Kept := TranscribeAtOnce(AAudio, Model, CP, FreeBefore, Params, Done, RunStarted, Result);
          // none left for the loop
          Done := Length(AAudio.Parts);
        end;
      end;
      for I := Done to High(AAudio.Parts) do
      begin
        PausePoint;
        if Terminated then
          Break;
        Started := Now;
        Paused := FPausedSeconds;
        FPartNo := I + 1;
        FPartOffset := AAudio.Parts[I].Offset;
        Status(Format('Part %d of %d "%s": decoding the audio ...', [I + 1, FPartCount, AAudio.Parts[I].Title]));
        Samples := AAudio.Read(I);
        FPartSeconds := WhisperSamplesSeconds(Samples);
        if Length(Samples) = 0 then
          Continue;
        Status(Format('Part %d of %d "%s": transcribing (the words appear as they are heard) ...', [I + 1,
          FPartCount, AAudio.Parts[I].Title]));
        // a benchmark: the part in three pieces, the middle one (chapter
        // material) timed; a build: the part whole, as one piece
        Edge := Round(BENCH_EDGE_SECONDS * WHISPER_SAMPLE_RATE);
        if FBenchmark and (Length(Samples) >= 3 * Edge) then
          Pieces := [0, Edge, Length(Samples) - Edge, Length(Samples)]
        else
          Pieces := [0, Length(Samples)];
        PartSeconds := FPartSeconds;
        PartWords := 0;
        Stop := False;
        for J := 0 to High(Pieces) - 1 do
        begin
          if Length(Pieces) = 2 then
            Piece := Samples
          else
            Piece := Copy(Samples, Pieces[J], Pieces[J + 1] - Pieces[J]);
          FPartSeconds := WhisperSamplesSeconds(Piece);
          // the status's times: on the joined time line
          FPartOffset := AAudio.Parts[I].Offset + Pieces[J] / WHISPER_SAMPLE_RATE;
          Timed := FBenchmark and (Length(Pieces) = 4) and (J = 1);
          PieceStarted := Now;
          PiecePaused := FPausedSeconds;
          if Timed then
          begin
            // the progress view's clock runs from here (BenchElapsed)
            FBenchPaused := PiecePaused;
            FBenchFrom := PieceStarted;
          end;
          // the timings below are this part's (the fallback counts are not:
          // LogTimings)
          if Assigned(Lib.Flat.whisper_reset_timings) then
            Lib.Flat.whisper_reset_timings(Model.Handle);
          Part := FRun.Execute(Piece);
          if Part.Cancelled then
          begin
            FBenchFrom := 0;
            Stop := True;
            Break;
          end;
          LogTimings(Model, 'the first pass');
          // a part that failed ends the build: going on gave a book with
          // part of its audio timed, reported as done, and kept the cut
          // transcript "for next time" (review, zip 73)
          if Part.ResultCode <> 0 then
          begin
            if (Kept > 0) and not FBenchmark then
              Log(Format('Parts 1 - %d are kept (%s): building it again goes on from part %d', [Kept,
                ExtractFileName(FPartialFile), Kept + 1]));
            raise EWhisperError.CreateFmt('Part %d of %d "%s" was not transcribed: %s', [I + 1, FPartCount,
              AAudio.Parts[I].Title, Part.ErrorMessage]);
          end;
          // as WhisperConsole: take out loops and echoes, then a second pass
          // over the stretches left without words
          WhisperCleanTranscription(Part, Prompt);
          Status(Format('Part %d of %d: second pass over stretches left without words ...', [I + 1, FPartCount]));
          FRun.FillGaps(Piece, Part);
          LogTimings(Model, 'with the second pass');
          if Timed then
          begin
            // the clock stops: the piece's time goes into the sum
            FBenchFrom := 0;
            // the chapter material's time; the time asleep is not its
            FSummary.BenchAudioSeconds := FSummary.BenchAudioSeconds + FPartSeconds;
            FSummary.BenchSeconds := FSummary.BenchSeconds + MilliSecondsBetween(Now, PieceStarted) / 1000 -
              (FPausedSeconds - PiecePaused);
          end;
          // the pause before a word is not the word: DTW starts the first
          // word after a pause in it (the next sentence lit too early)
          TrimWords(Part, Piece);
          WhisperAppendTranscription(Result, Part, AAudio.Parts[I].Offset + Pieces[J] / WHISPER_SAMPLE_RATE);
          Inc(PartWords, Length(Part.Words));
          // keep the language the first part was heard in
          if SameText(Params.Language, WHISPER_LANGUAGE_AUTO) and (Part.LanguageCode <> '') then
            Params.Language := Part.LanguageCode;
          FDoneSeconds := FDoneSeconds + FPartSeconds;
        end;
        Piece := nil;
        FPartSeconds := PartSeconds;
        if Stop then
          Break;
        // the time paused for sleep is not the part's
        Log(Format('Part %d of %d "%s": %.0f s of audio, %d words, %.1f s', [I + 1, Length(AAudio.Parts),
          AAudio.Parts[I].Title, FPartSeconds, PartWords, MilliSecondsBetween(Now, Started) / 1000 -
          (FPausedSeconds - Paused)]));
        // kept part by part: a stop (Steam's Exit Game, a crash, Cancel)
        // loses at most the part being transcribed
        Kept := I + 1;
        if (FDiagnostic = '') and not FBenchmark then
          SavePartial(Result, AAudio.Parts, Kept, Params.Language, FPriorSeconds +
            MilliSecondsBetween(Now, RunStarted) / 1000 - FPausedSeconds);
      end;
      if Terminated and not FBenchmark and (Kept > 0) and (Kept < Length(AAudio.Parts)) then
        Log(Format('Stopped after part %d of %d: parts 1 - %d are kept (%s) - building it again goes on from ' +
          'part %d', [Kept, FPartCount, Kept, ExtractFileName(FPartialFile), Kept + 1]));
    finally
      FreeAndNil(FRun);
    end;
  finally
    Params.Free;
    Model.Free;
  end;
end;

function TBuildThread.BenchElapsed: Double;
var
  From: TDateTime;
begin
  Result := FSummary.BenchSeconds;
  From := FBenchFrom;
  if From <> 0 then
    Result := Result + Max(0.0, MilliSecondsBetween(Now, From) / 1000 - (FPausedSeconds - FBenchPaused));
end;

procedure TBuildThread.ScoreBenchmark(const AAligned: TWhisperAlignedWordArray;
  const AParts: TWhisperAudioPartArray);
var
  Ranges: TArray<Double>;
  I, K: Integer;
  T: Double;
begin
  FSummary.Benchmark := True;
  FSummary.BenchWords := 0;
  FSummary.BenchMatched := 0;
  // the chapter material on the joined time line: the parts transcribed
  // in three pieces (Transcribe), each without its two edges
  Ranges := nil;
  for I := 0 to High(AParts) do
    if AParts[I].Duration * WHISPER_SAMPLE_RATE >= 3 * Round(BENCH_EDGE_SECONDS * WHISPER_SAMPLE_RATE) then
      Ranges := Ranges + [AParts[I].Offset + BENCH_EDGE_SECONDS,
        AParts[I].Offset + AParts[I].Duration - BENCH_EDGE_SECONDS];
  // the words timed in it, as the verdict counts them (not spoken words
  // have no time)
  for I := 0 to High(AAligned) do
  begin
    if (AAligned[I].T0 < 0) or not (AAligned[I].Match in [wamExact, wamSimilar, wamInterpolated, wamNotHeard,
      wamMoved]) then
      Continue;
    T := AAligned[I].T0 / WHISPER_TICKS_PER_SECOND;
    K := 0;
    while K < High(Ranges) do
    begin
      if (T >= Ranges[K]) and (T < Ranges[K + 1]) then
      begin
        Inc(FSummary.BenchWords);
        if AAligned[I].Match in [wamExact, wamSimilar] then
          Inc(FSummary.BenchMatched);
        Break;
      end;
      Inc(K, 2);
    end;
  end;
  Log('');
  if (FSummary.BenchSeconds > 0) and (FSummary.BenchWords > 0) then
    Log(Format('BENCHMARK - chapter material only (every section without its first and last %d s): %s of ' +
      'audio transcribed in %s = %.1fx real time; %d of its %d words (%.1f %%) heard as the book has them, ' +
      'exactly or nearly', [BENCH_EDGE_SECONDS, WhisperTimeToStr(Round(FSummary.BenchAudioSeconds * 100)),
      WhisperTimeToStr(Round(FSummary.BenchSeconds * 100)), FSummary.BenchAudioSeconds / FSummary.BenchSeconds,
      FSummary.BenchMatched, FSummary.BenchWords, FSummary.BenchMatched * 100 / FSummary.BenchWords]))
  else
    Log('BENCHMARK - no chapter material was timed (no section long enough)');
end;


{ AText's words as the differences compare them (zip 554 - the owner,
  2026-12-02: "if some text is hyphenated and spoken the hypenated version
  can be missed"): lower case, apostrophes dropped ("don't" = "dont"),
  split at everything not a letter or digit (hyphens: "well-known" =
  "well known"), numbers as words ("25" and "25th" as Whisper's number
  words, so "twenty-five" = "25"). }
function DiffTokens(const AText: string): TArray<string>;
var
  W, Num: string;
  C: Char;
  R: TArray<string>;

  procedure Flush;
  var
    N: Int64;
    Ordinal: Boolean;
  begin
    if W = '' then
      Exit;
    Num := W;
    Ordinal := False;
    if (Length(Num) > 2) and (EndsText('st', Num) or EndsText('nd', Num) or EndsText('rd', Num) or
      EndsText('th', Num)) and CharInSet(Num[Length(Num) - 2], ['0'..'9']) then
    begin
      SetLength(Num, Length(Num) - 2);
      Ordinal := True;
    end;
    if (Length(Num) <= 15) and TryStrToInt64(Num, N) and (N >= 0) then
      // the number's words, split as any text
      R := R + DiffTokens(WhisperNumberWords(N, Ordinal))
    else
      R := R + [W];
    W := '';
  end;

begin
  R := nil;
  W := '';
  for C in AText do
    if C.IsLetterOrDigit then
      W := W + C.ToLower
    else if (C = '''') or (C = #$2019) then
      // inside a word: dropped, the word goes on
    else
      Flush;
  Flush;
  Result := R;
end;

{ How many of A's and B's words line up, in order (the longest common
  subsequence); 0 when the two are too long to compare (a stretch that big
  is a difference anyway). }
function DiffCommon(const A, B: TArray<string>): Integer;
const
  // 4 million comparisons at most: a few ms
  DIFF_COMPARE_MAX = 4000000;
var
  Prev, Cur: TArray<Integer>;
  I, J: Integer;
begin
  Result := 0;
  if (Length(A) = 0) or (Length(B) = 0) or (Int64(Length(A)) * Length(B) > DIFF_COMPARE_MAX) then
    Exit;
  SetLength(Prev, Length(B) + 1);
  SetLength(Cur, Length(B) + 1);
  for I := 0 to High(A) do
  begin
    Cur[0] := 0;
    for J := 0 to High(B) do
      if A[I] = B[J] then
        Cur[J + 1] := Prev[J] + 1
      else
        Cur[J + 1] := Max(Prev[J + 1], Cur[J]);
    Prev := Copy(Cur, 0, Length(Cur));
  end;
  Result := Prev[Length(B)];
end;

const
  { The differences' file: beside the output, after its name (as the
    build's .log). }
  DIFF_SUFFIX = '.differences.txt';
  { A stretch of the text alone, or of the narration alone, is listed
    from this many words (fewer: a word misheard or dropped). }
  DIFF_MIN_WORDS = 3;
  { A stretch where the text and the narration both have words is
    listed from this many words on one side (shorter ones are mostly
    Whisper mishearing a phrase). }
  DIFF_CHANGED_MIN_WORDS = 6;
  { The most words quoted of one stretch. }
  DIFF_QUOTE_MAX = 80;
  { Words of the book quoted before and after a stretch. }
  DIFF_CONTEXT_WORDS = 8;

procedure TBuildThread.WriteDifferences(const ASplit: TWhisperStringArray;
  const AAligned: TWhisperAlignedWordArray; const AWords: TWhisperWordArray;
  const AParts: TWhisperAudioPartArray);
var
  Anchors: TArray<Integer>;
  L: TStringList;
  Diff: TBuildDifference;
  BookWords, HeardWords: TArray<string>;
  Common, TextLeft, HeardLeft: Integer;
  Kind, FileName: string;
  T, LastJ: Int64;
  I, K, A, B, J0, J1, BookN, HeardN, NotHeardN, Places, TextOnly, HeardOnly, Changed, Gaps: Integer;

  { ASplit's words AFrom .. ATo, DIFF_QUOTE_MAX at most. }
  function BookText(AFrom, ATo: Integer): string;
  var
    N: Integer;
  begin
    Result := '';
    AFrom := Max(AFrom, 0);
    ATo := Min(ATo, High(ASplit));
    for N := AFrom to Min(ATo, AFrom + DIFF_QUOTE_MAX - 1) do
      Result := Result + ' ' + ASplit[N];
    if ATo - AFrom >= DIFF_QUOTE_MAX then
      Result := Result + ' ...';
    Result := Trim(Result);
  end;

  { The transcript's words AFrom .. ATo, DIFF_QUOTE_MAX at most. }
  function HeardText(AFrom, ATo: Integer): string;
  var
    N: Integer;
  begin
    Result := '';
    for N := AFrom to Min(ATo, AFrom + DIFF_QUOTE_MAX - 1) do
      Result := Result + ' ' + AWords[N].Text;
    if ATo - AFrom >= DIFF_QUOTE_MAX then
      Result := Result + ' ...';
    Result := Trim(Result);
  end;

  { ATime (10 ms units, the joined time line) with its part and the time
    in it. }
  function TimeText(ATime: Int64): string;
  var
    N: Integer;
    Start: Int64;
  begin
    Result := WhisperTimeToStr(ATime);
    for N := High(AParts) downto 0 do
    begin
      Start := Round(AParts[N].Offset * WHISPER_TICKS_PER_SECOND);
      if ATime >= Start then
      begin
        Result := Format('%s (part %d "%s", %s)', [Result, N + 1, AParts[N].Title,
          WhisperTimeToStr(ATime - Start)]);
        Exit;
      end;
    end;
  end;

begin
  // the book words heard as the book has them, in the order they were
  // heard (a word paired out of order - moved, or a coincidence - is not
  // a fixed point)
  Anchors := nil;
  FDifferences := nil;
  LastJ := -1;
  for I := 0 to High(AAligned) do
    if (AAligned[I].Match in [wamExact, wamSimilar]) and (AAligned[I].WordIndex > LastJ) then
    begin
      Anchors := Anchors + [I];
      LastJ := AAligned[I].WordIndex;
    end;
  FileName := FOutFile + DIFF_SUFFIX;
  L := TStringList.Create;
  try
    Places := 0;
    TextOnly := 0;
    HeardOnly := 0;
    Changed := 0;
    Gaps := 0;
    L.Add('Where the text and the narration disagree');
    L.Add('');
    L.Add('Book:  ' + FBookFile);
    if FAudioFiles.Count = 1 then
      L.Add('Audio: ' + FAudioFiles[0])
    else if FAudioFiles.Count > 1 then
      L.Add(Format('Audio: %d files, from %s', [FAudioFiles.Count, FAudioFiles[0]]));
    L.Add('Made:  ' + FormatDateTime('yyyy-mm-dd hh:nn', Now) + ' by EpubBuilder ' + VersionText + ', ' +
      ExtractFileName(FModelFile));
    L.Add('');
    L.Add('"text" is the book''s own words; "heard" is Whisper''s transcription of the narration - close to');
    L.Add('what was said, not the printed words. Listed: a stretch of the text alone or of the narration alone');
    L.Add(Format('of %d words or more, and a stretch where both differ of %d words or more on one side', [DIFF_MIN_WORDS,
      DIFF_CHANGED_MIN_WORDS]));
    L.Add('(shorter ones are mostly mishearing). Times are on the whole recording, then in the part.');
    L.Add('');
    if Length(Anchors) < 2 then
      L.Add('Too little of the narration was heard as the book has it to compare them: is this the right ' +
        'recording for this book?')
    else
    begin
      // before the first and after the last word heard: front and back
      // matter, the recording's opening and closing announcements - normal,
      // counted only
      L.Add(Format('Before the first word heard as the book has it: %d words of the book, %d words heard (title ' +
        'pages, the recording''s opening).', [Anchors[0], AAligned[Anchors[0]].WordIndex]));
      L.Add(Format('After the last: %d words of the book, %d words heard (back matter, the closing).',
        [High(AAligned) - Anchors[High(Anchors)], High(AWords) - AAligned[Anchors[High(Anchors)]].WordIndex]));
      L.Add('');
      for K := 0 to High(Anchors) - 1 do
      begin
        A := Anchors[K];
        B := Anchors[K + 1];
        J0 := AAligned[A].WordIndex + 1;
        J1 := AAligned[B].WordIndex - 1;
        HeardN := Max(0, J1 - J0 + 1);
        BookN := 0;
        NotHeardN := 0;
        for I := A + 1 to B - 1 do
        begin
          // punctuation is no word; a moved word was read elsewhere
          if AAligned[I].Match in [wamNone, wamMoved] then
            Continue;
          Inc(BookN);
          if AAligned[I].Match = wamNotHeard then
            Inc(NotHeardN);
        end;
        if (BookN < DIFF_MIN_WORDS) and (HeardN < DIFF_MIN_WORDS) then
          Continue;
        // Whisper's own gap (nothing transcribed for a while): most likely
        // read - not a difference of the texts
        if (HeardN < DIFF_MIN_WORDS) and (NotHeardN * 2 > BookN) then
        begin
          Inc(Gaps);
          Continue;
        end;
        // what each side SAYS, compared (zip 554): a hyphenated word read
        // as two, a number read as words, "don't" heard as "dont" - and a
        // word heard as the book has it that is no fixed point (two book
        // words paired with one heard) - line up; only what is left over
        // on either side counts
        BookWords := nil;
        for I := A + 1 to B - 1 do
          if not (AAligned[I].Match in [wamNone, wamMoved]) then
            BookWords := BookWords + DiffTokens(ASplit[I]);
        HeardWords := nil;
        for I := J0 to J1 do
          HeardWords := HeardWords + DiffTokens(AWords[I].Text);
        Common := DiffCommon(BookWords, HeardWords);
        TextLeft := Length(BookWords) - Common;
        HeardLeft := Length(HeardWords) - Common;
        if (TextLeft < DIFF_MIN_WORDS) and (HeardLeft < DIFF_MIN_WORDS) then
          Continue;
        if HeardLeft < DIFF_MIN_WORDS then
        begin
          Kind := 'in the text, not read';
          Inc(TextOnly);
        end
        else if TextLeft < DIFF_MIN_WORDS then
        begin
          Kind := 'read, not in the text';
          Inc(HeardOnly);
        end
        else
        begin
          if Max(TextLeft, HeardLeft) < DIFF_CHANGED_MIN_WORDS then
            Continue;
          Kind := 'the text and the narration differ';
          Inc(Changed);
        end;
        Inc(Places);
        if HeardN > 0 then
          T := AWords[J0].T0
        else
          T := AAligned[A].T1;
        // into the book: two lists - the text not read starts after the
        // word read before it; the narration not in the text starts where
        // it was heard (a place that differs is on both)
        if TextLeft >= DIFF_MIN_WORDS then
        begin
          Diff := Default(TBuildDifference);
          Diff.Kind := edkText;
          Diff.Time := AAligned[A].T1;
          Diff.Words := TextLeft;
          FDifferences := FDifferences + [Diff];
        end;
        if HeardLeft >= DIFF_MIN_WORDS then
        begin
          Diff := Default(TBuildDifference);
          Diff.Kind := edkAudio;
          Diff.Time := AWords[J0].T0;
          Diff.Words := HeardLeft;
          Diff.Text := HeardText(J0, J1);
          FDifferences := FDifferences + [Diff];
        end;
        L.Add(Format('%d. at %s - %s', [Places, TimeText(T), Kind]));
        L.Add('   before: ... ' + BookText(A - DIFF_CONTEXT_WORDS + 1, A));
        if BookN > 0 then
          L.Add(Format('   text (%d words, %d not heard): %s', [BookN, TextLeft, BookText(A + 1, B - 1)]));
        if HeardN > 0 then
          L.Add(Format('   heard (%d words, %d not in the text): %s', [HeardN, HeardLeft, HeardText(J0, J1)]));
        L.Add('   after:  ' + BookText(B, B + DIFF_CONTEXT_WORDS - 1) + ' ...');
        L.Add('');
      end;
      if Places = 0 then
        L.Add('No difference found: the narration follows the text.');
      if Gaps > 0 then
        L.Add(Format('(%d stretches where Whisper heard nothing for a while are left out: most likely read, ' +
          'only not transcribed.)', [Gaps]));
    end;
    try
      L.WriteBOM := False;
      L.SaveToFile(FileName, TEncoding.UTF8);
      Log('');
      Log(Format('DIFFERENCES - %d places where the text and the narration disagree (%d in the text, not read; ' +
        '%d read, not in the text; %d differ): %s', [Places, TextOnly, HeardOnly, Changed, FileName]));
    except
      on E: Exception do
        Log('The differences were not written: ' + E.Message);
    end;
  finally
    L.Free;
  end;
end;

procedure TBuildThread.LogResults(const AStats: TWhisperAlignStats; AHeard: Integer;
  const ASplit: TWhisperStringArray; const AAligned: TWhisperAlignedWordArray;
  const ARegions: TWhisperAlignRegionArray);
var
  Timed, Matched, I, K, Shown, Edges, FirstRead, LastRead, Listed: Integer;
  Share: Double;
  Quote, Where, Verdict: string;
  Regions: TWhisperAlignRegionArray;

  { ACount as 'N (P %)' of the book words. }
  function Part(ACount: Integer): string;
  begin
    if AStats.BookWords > 0 then
      Result := Format('%d (%.1f %%)', [ACount, ACount * 100 / AStats.BookWords])
    else
      Result := IntToStr(ACount);
  end;

begin
  Timed := AStats.Exact + AStats.Similar + AStats.Interpolated + AStats.NotHeard + AStats.Moved;
  Matched := AStats.Exact + AStats.Similar;
  Log('');
  Log(Format('RESULTS - %d words in the book (to the aligner), %d heard by Whisper', [AStats.BookWords, AHeard]));
  Log('  Exact:        ' + Part(AStats.Exact) + ' - heard as the book has it; timed by what was heard.');
  Log('  Similar:      ' + Part(AStats.Similar) + ' - heard a little differently (a name, a spelling, an ' +
    'old word); timed by what was heard.');
  Log('  Moved:        ' + Part(AStats.Moved) + ' - read in another place than the book has them (a ' +
    'footnote read where it is called); timed where they were read.');
  Log('  Interpolated: ' + Part(AStats.Interpolated) + ' - not heard clearly between heard words; timed by ' +
    'sharing out the time between them (worth a listen when there are many in a row).');
  Log('  Not heard:    ' + Part(AStats.NotHeard) + ' - a silence in the transcript where the book goes on; ' +
    'timed like interpolated words.');
  Log('  Not spoken:   ' + Part(AStats.NotSpoken) + ' - in the book but not in the recording (title pages, ' +
    'notes, a licence); left without highlight.');
  if Timed > 0 then
    Share := Matched * 100 / Timed
  else
    Share := 0;
  FSummary.HeardWords := AHeard;
  FSummary.Stats := AStats;
  FSummary.Matched := Share;
  if Share >= 98 then
    FSummary.Verdict := 'very good'
  else if Share >= 93 then
    FSummary.Verdict := 'good'
  else if Share >= 80 then
    FSummary.Verdict := 'usable'
  else
    FSummary.Verdict := 'poor';
  if Share >= 98 then
    Verdict := 'very good'
  else if Share >= 93 then
    Verdict := 'good'
  else if Share >= 80 then
    Verdict := 'usable - listen to the stretches below'
  else
    Verdict := 'poor - is this the right recording for this book (or the right order of files)?';
  Log(Format('  Verdict: %.1f %% of the timed words were matched to what was heard: %s.', [Share, Verdict]));
  // not spoken before the first or after the last word read is front and
  // back matter (a title page, a licence, about the author): normal.
  // Inside the book it is text the recording leaves out - or audio missing
  // from the list. Words read count by their place in the book: exact or
  // similar (moved words - footnotes read where they are called - may sit
  // after the back matter and do not count).
  FirstRead := -1;
  LastRead := -1;
  for I := 0 to High(AAligned) do
    if AAligned[I].Match in [wamExact, wamSimilar] then
    begin
      if FirstRead < 0 then
        FirstRead := I;
      LastRead := I;
    end;
  if FirstRead < 0 then
  begin
    // nothing read: no front or back matter to tell apart
    FirstRead := 0;
    LastRead := High(AAligned);
  end;
  Edges := 0;
  for I := 0 to High(ARegions) do
    if (ARegions[I].Match = wamNotSpoken) and ((ARegions[I].Last < FirstRead) or (ARegions[I].First > LastRead)) then
      Inc(Edges, ARegions[I].Last - ARegions[I].First + 1);
  FSummary.EdgeWords := Edges;
  if Edges > 0 then
    Log(Format('  Of the not spoken words, %d are before the first or after the last word read: front and back ' +
      'matter, normal (not listed below; the text is still in the book).', [Edges]));
  // a tenth of the book or more around what was read is more than title
  // pages and a licence: extras in the EPUB (an introduction, a preview,
  // another book) or a recording of only part of the book - the verdict
  // counts only the timed words and does not show it
  if Edges > AStats.BookWords div 10 then
    Log(Format('  %d words (%.1f %%) are before the first or after the last word read - more front and back ' +
      'matter than a book usually has: extras in the EPUB, another edition, or a recording of only part of ' +
      'the book. Check where the reading starts and ends.', [Edges, Edges * 100 / AStats.BookWords]));
  if AStats.NotSpoken - Edges > AStats.BookWords div 10 then
    Log(Format('  %d words inside the book are not in the recording: check that every audio file is in the ' +
      'list, in order.', [AStats.NotSpoken - Edges]));
  // the longest stretches first (a copy: shown ones are marked in it);
  // front and back matter left out - still in the book, only not listed
  Regions := Copy(ARegions, 0, Length(ARegions));
  for I := 0 to High(Regions) do
    if (Regions[I].Match = wamNotSpoken) and ((Regions[I].Last < FirstRead) or (Regions[I].First > LastRead)) then
      Regions[I].Last := Regions[I].First - 1;
  Listed := 0;
  for I := 0 to High(Regions) do
    if Regions[I].Last >= Regions[I].First then
      Inc(Listed);
  if Listed = 0 then
    Exit;
  Log(Format('  Stretches of %d or more words worth a look (longest first, at most %d):', [REGION_MIN_WORDS,
    REGIONS_SHOWN]));
  Shown := 0;
  while Shown < Min(REGIONS_SHOWN, Listed) do
  begin
    K := -1;
    for I := 0 to High(Regions) do
      if (Regions[I].Last >= Regions[I].First) and
        ((K < 0) or (Regions[I].Last - Regions[I].First > Regions[K].Last - Regions[K].First)) then
        K := I;
    if K < 0 then
      Break;
    Quote := '';
    for I := Regions[K].First to Min(Regions[K].Last, Regions[K].First + QUOTE_WORDS - 1) do
      Quote := Quote + ' ' + ASplit[I];
    if Regions[K].Last - Regions[K].First >= QUOTE_WORDS then
      Quote := Quote + ' ...';
    if Regions[K].Time < 0 then
      Where := 'before the recording starts'
    else
      Where := 'at ' + WhisperTimeToStr(Regions[K].Time);
    Log(Format('    %d words %s, %s:%s', [Regions[K].Last - Regions[K].First + 1,
      WhisperAlignMatchName(Regions[K].Match), Where, Quote]));
    Regions[K].Last := Regions[K].First - 1;   // shown
    Inc(Shown);
  end;
end;

procedure TBuildThread.StyleWords(ABook: TEpubBook; const ASplit: TWhisperStringArray;
  const AWordOf: TWhisperIndexArray; const AWords: TWhisperWordArray; var AAligned: TWhisperAlignedWordArray;
  var AStats: TWhisperAlignStats; out AShown: TWhisperAlignedWordArray; out AShownStats: TWhisperAlignStats; out AMarks: TScriptMarks;
  out AFacts: TScriptFacts);
var
  Split: TScriptMarks;
  Report: TBookStyleReport;
  I, First, Last, Silent: Integer;
begin
  AShown := AAligned;
  AShownStats := AStats;
  AMarks := nil;
  FPlayBegins := -1;
  AFacts := Default(TScriptFacts);
  if FBenchmark then
    Exit;
  if FStyle = bsBook then
  begin
    // a word in the log only: whatever goes wrong here is no matter of the
    // build's
    try
      MarkScript(ABook, AFacts);
      if LooksLikePlay(AFacts) then
        Log(Format('This book looks like a play (%d speakers'' names): built in the style "%s", names nobody ' +
          'reads are not lit. It is built as a %s, as asked.', [AFacts.Names, BOOK_STYLES[bsPlay].Title,
          BOOK_STYLES[FStyle].Title]));
    except
      on E: Exception do
        DebugLog('looking for speakers'' names: ' + E.Message);
    end;
    Exit;
  end;
  AMarks := MarkScript(ABook, AFacts);
  SetLength(Split, Length(AWordOf));
  for I := 0 to High(AWordOf) do
    Split[I] := AMarks[AWordOf[I]];
  Report := ApplyBookStyle(FStyle, ASplit, Split, AAligned, AStats);
  Log('');
  Log(Format('STYLE - %s: %d speakers'' names and %d stage directions in what was read',
    [BOOK_STYLES[FStyle].Title, Report.Names, Report.Directions]));
  if Report.Names = 0 then
    Log('  No speakers'' names were found: is this a play, with the names before the speeches?')
  else if Report.NamesRead then
    Log('  The names are read out in this recording: lit as any other word')
  else
    Log(Format('  Names not read, so not lit: %d (%d of them had taken the same name said beside them)',
      [Report.NamesUnlit, Report.NamesGivenBack]));
  Log(Format('  Directions not read, so not lit: %d', [Report.DirectionsUnlit]));
  FPlayBegins := PlayBegins(Split, AAligned, AWords);
  if FPlayBegins >= 0 then
    Log('  The play begins at ' + WhisperTimeToStr(FPlayBegins) + ', after the recording''s opening: a reader starts ' +
      'there');
  // the figures are of what should have been heard; front and back matter
  // (LogResults: before the first word heard and after the last) is counted
  // whole, names and all
  First := 0;
  while (First <= High(AAligned)) and not (AAligned[First].Match in [wamExact, wamSimilar]) do
    Inc(First);
  Last := High(AAligned);
  while (Last > First) and not (AAligned[Last].Match in [wamExact, wamSimilar]) do
    Dec(Last);
  AShown := Copy(AAligned, 0, Length(AAligned));
  AShownStats := AStats;
  Silent := 0;
  for I := First to Last do
    if (Split[I].Part <> spSaid) and (AShown[I].Match = wamNotSpoken) then
    begin
      AShown[I].Match := wamNone;
      Inc(Silent);
    end;
  Dec(AShownStats.NotSpoken, Silent);
  Inc(AShownStats.Punctuation, Silent);
end;

procedure TBuildThread.WriteScript(AWriter: TEpubWriter; const AMarks: TScriptMarks; const AFacts: TScriptFacts;
  const ANumbers: TWhisperIndexArray; const ATimes: TWhisperFileTimeArray;
  const AJoined: TWhisperAlignedWordArray);
const
  { Speakers named in the log, those with most to say first. }
  NAMED_MOST = 12;
var
  Stretches: TScriptStretchArray;
  Names: TWhisperStringArray;
  Who: TStringList;
  Seconds: array of Double;
  Speeches, Last: array of Integer;
  I, K, N, Best: Integer;
  Line: string;
begin
  if Length(AMarks) = 0 then
    Exit;
  Stretches := SpeechStretches(AMarks, ANumbers, ATimes, AJoined);
  Who := TStringList.Create;
  try
    for I := 0 to High(Stretches) do
    begin
      Names := SpeakerNames(AFacts, Stretches[I].Speaker);
      for K := 0 to High(Names) do
      begin
        AWriter.AddSpeech(Names[K], Stretches[I].Speech, Stretches[I].FileIndex, Stretches[I].Start,
          Stretches[I].Stop, Stretches[I].NameWord, Stretches[I].NameWords);
        N := Who.IndexOf(Names[K]);
        if N < 0 then
        begin
          N := Who.Add(Names[K]);
          SetLength(Seconds, N + 1);
          SetLength(Speeches, N + 1);
          SetLength(Last, N + 1);
          Seconds[N] := 0;
          Speeches[N] := 0;
          Last[N] := 0;
        end;
        Seconds[N] := Seconds[N] + Stretches[I].Stop - Stretches[I].Start;
        if Last[N] <> Stretches[I].Speech then
          Inc(Speeches[N]);
        Last[N] := Stretches[I].Speech;
      end;
    end;
    Line := '';
    for I := 1 to Min(NAMED_MOST, Who.Count) do
    begin
      Best := 0;
      for N := 1 to Who.Count - 1 do
        if Seconds[N] > Seconds[Best] then
          Best := N;
      if Line <> '' then
        Line := Line + ', ';
      Line := Line + Format('%s %d (%s)', [Who[Best], Speeches[Best], WhisperTimeToStr(Round(Seconds[Best]) * 100)]);
      Seconds[Best] := -1;
    end;
    if Who.Count > NAMED_MOST then
      Line := Line + Format(' and %d more', [Who.Count - NAMED_MOST]);
    Log(Format('Who speaks: %d speaker(s) - speeches and time: %s', [Who.Count, IfThen(Line = '', 'none', Line)]));
  finally
    Who.Free;
  end;
end;

procedure TBuildThread.Execute;
var
  Marks: TScriptMarks;
  Facts: TScriptFacts;
  Book: TEpubBook;
  FF: TFFmpegLibrary;
  Audio: TWhisperAudioSet;
  Given, Split: TWhisperStringArray;
  Numbers, Map, WordOf: TWhisperIndexArray;
  R: TWhisperTranscription;
  Parts: TWhisperAudioPartArray;
  OwnFirst, OwnLast: Integer;
  Aligned, Shown, Joined: TWhisperAlignedWordArray;
  Stats, ShownStats: TWhisperAlignStats;
  Times: TWhisperFileTimeArray;
  Files: TStringList;
  Writer: TEpubWriter;
  Report: TEpubWriteReport;
  I, K, N: Integer;
  Started: TDateTime;
  Dev: TWhisperDevice;
  EpubFile, Note, CoverExt: string;
  BookCover, CoverData: TBytes;
begin
  Book := nil;
  FF := nil;
  Audio := nil;
  Files := nil;
  Writer := nil;
  try
    try
      // 1. the book's words (the contents page left out: never read aloud)
      Progress(0);
      Status('Reading the book ...');
      // a MOBI is built from an EPUB 3 made from it
      EpubFile := BookAsEpub(FBookFile, Note);
      if Note <> '' then
        Log(Note);
      Book := TEpubBook.Create(EpubFile);
      SetLength(Given, Book.WordCount);
      SetLength(Numbers, Book.WordCount);
      N := 0;
      if OwnWords(Book, OwnFirst, OwnLast) then
        Log(Format('Project Gutenberg''s notices are left out: %d words before the book, %d after it', [OwnFirst,
          Book.WordCount - 1 - OwnLast]));
      for I := OwnFirst to OwnLast do
        if Book.Words[I].Role <> ewrNav then
        begin
          Given[N] := Book.Words[I].Text;
          Numbers[N] := I;
          Inc(N);
        end;
      SetLength(Given, N);
      SetLength(Numbers, N);
      if N = 0 then
        raise EEpubError.Create('The book has no words to read aloud');
      FLanguage := PrimaryLanguage(Book.Language);
      Log(Format('Book: %s - %d words, language %s', [Book.Title, N, IfThen(FLanguage = '', 'not given',
        FLanguage)]));
      // ISO 639's "undetermined", "multiple", "no linguistic content": as
      // good as not given (Whisper detects it; the English prompt)
      if (FLanguage = 'und') or (FLanguage = 'mul') or (FLanguage = 'zxx') then
        FLanguage := '';
      // the user's language over the book's tag (owner, 2026-11-19: a tag
      // can be wrong - Ender in Exile said ru - or und)
      if FForceLanguage <> '' then
      begin
        Log(Format('Language: %s, chosen in the builder (the book says %s)', [FForceLanguage,
          IfThen(Book.Language = '', 'nothing', Book.Language)]));
        FLanguage := FForceLanguage;
      end;

      // 2. the audio, in parts
      Status('Opening the audio ...');
      FF := OpenFFmpeg;
      Log(FF.Description);
      Audio := TWhisperAudioSet.Create(FF, FAudioFiles, FChapters);
      FTotalSeconds := 0;
      for I := 0 to High(Audio.Parts) do
        FTotalSeconds := FTotalSeconds + Audio.Parts[I].Duration;
      FSummary.AudioSeconds := FTotalSeconds;
      FSummary.Files := Audio.Files.Count;
      FSummary.Parts := Length(Audio.Parts);
      // the device by what it is: '' (whisper.cpp's choice) as the device
      // it takes
      if BuilderFindDevice(FDevice, Dev) then
      begin
        FSummary.Device := Dev.Name;
        FSummary.DeviceText := WhisperDeviceText(Dev);
      end
      else
        FSummary.Device := FDevice;
      FSummary.Machine := MachineText;
      FSummary.Diagnostic := FDiagnostic;
      FSummary.Language := FLanguage;
      FSummary.Title := Book.Title;
      Log(Format('Audio: %d file(s), %d part(s), about %s', [Audio.Files.Count, Length(Audio.Parts),
        WhisperTimeToStr(Round(FTotalSeconds * 100))]));
      AudioLength(FTotalSeconds);
      Progress(5);
      if Terminated then
        Exit;

      // 3. the transcript: a saved one when it fits, else transcribed
      if ReadSaved(Audio.Parts, R, Parts) then
      begin
        FSummary.SavedTranscript := True;
        FSummary.Model := FSavedModel;
        if Pos(TRIMMED_MARK, WhisperLoadTextFile(FJsonFile)) = 0 then
        begin
          TrimSaved(R, Audio);
          if Terminated then
            Exit;
          // still the words of its own model and date
          SaveTranscript(R, Parts, FSavedModel, FSavedMade);
        end;
      end
      else
      begin
        Status('Loading the model ...');
        Started := Now;
        R := Transcribe(Audio);
        // the parts of an earlier run counted with their own time; the
        // time asleep not at all
        FSummary.TranscribeSeconds := FPriorSeconds + MilliSecondsBetween(Now, Started) / 1000 - FPausedSeconds;
        FSummary.Model := ExtractFileName(FModelFile);
        if FPausedSeconds > 0 then
          Log(Format('Paused for the system''s sleep: %s in all (not counted as transcribing)',
            [WhisperTimeToStr(Round(FPausedSeconds * 100))]));
        if Terminated then
        begin
          Log('Cancelled');
          Exit;
        end;
        Parts := Audio.Parts;
        if FDiagnostic <> '' then
          // its words are not a normal build's: a later build must not
          // take them for its own (a saved or part-way transcript of a
          // normal build is left as it is)
          Log(Format('DIAGNOSTIC build (%s): the transcript is not kept for next time', [FDiagnostic]))
        else if FBenchmark then
          // every benchmark transcribes all of its audio
          Log('Benchmark: the transcript is not kept for next time')
        else
        begin
          SaveTranscript(R, Parts, ExtractFileName(FModelFile), FormatDateTime('yyyy-mm-dd hh:nn', Now));
          Log(Format('Transcript kept for next time: %s (%d words)', [FJsonFile, Length(R.Words)]));
          // the whole transcript is kept: the parts so far are not needed
          try
            if FileExists(FPartialFile) then
              TFile.Delete(FPartialFile);
          except
            // left behind: the next build of this output starts afresh anyway
            // (ReadPartial's checks), or is read whole from FJsonFile
          end;
        end;
      end;
      Progress(90);
      if Terminated then
        Exit;

      // 4. align (a word of the EPUB may hold dashes: the aligner gets its
      // parts) and move the times into each audio file
      Status('Aligning the transcript with the book ...');
      Split := WhisperSplitBookWords(Given, Map);
      Aligned := WhisperAlignText(Split, R.Words, Stats);
      N := UnreadEdges(Split, R.Words, Aligned, Stats);
      if N > 0 then
        Log(Format('Something else was read in the place of %d words at the front or back of the book: not timed',
          [N]));
      SetLength(WordOf, Length(Split));
      for I := 0 to High(Split) do
        WordOf[I] := Numbers[Map[I]];
      StyleWords(Book, Split, WordOf, R.Words, Aligned, Stats, Shown, ShownStats, Marks, Facts);
      Joined := WhisperJoinAligned(Aligned, Map, Length(Given));
      LogResults(ShownStats, Length(R.Words), Split, Shown, WhisperAlignRegions(Shown, REGION_MIN_WORDS));
      if FBenchmark then
        ScoreBenchmark(Aligned, Parts)
      else if FDiagnostic = '' then
        WriteDifferences(Split, Shown, R.Words, Parts);
      Files := WhisperPartFiles(Parts);
      Times := WhisperWordFileTimes(Joined, Parts, Files);
      Progress(93);
      if Terminated then
        Exit;

      // 5. the book with overlays and the audio inside
      Writer := TEpubWriter.Create(Book);
      // marked as ours: choosing this book again is warned about
      Writer.WrittenBy := 'EpubBuilder';
      // for the readers: how it was built
      if FStyle <> bsBook then
        Writer.Style := BOOK_STYLES[FStyle].Name;
      // the cover: the user's from the Covers folder, else the audiobook's
      // when the book has none or a picture no cover is shaped like (The
      // Sword of Shannara's MOBI: Word 2000's logo, 680 x 510)
      BookCover := nil;
      if Book.CoverPath <> '' then
        try
          BookCover := Book.Zip.ReadBytes(Book.CoverPath);
        except
          BookCover := nil;
        end;
      ChooseCover(GCoverFolder, [ChangeFileExt(ExtractFileName(FBookFile), ''),
        ChangeFileExt(ExtractFileName(FOutFile), ''), Book.Title], BookCover, Files, FCoverChoice, CoverData,
        CoverExt, Note);
      Log(Note);
      if Length(CoverData) > 0 then
        Writer.SetCover(CoverData, CoverExt);
      for I := 0 to Files.Count - 1 do
        Writer.AddAudioFile(Files[I]);
      // the recording's chapters (or its files) as chapter marks: the
      // reader steps by them when the book's contents list does not give
      // chapters that are read (Night Watch: none in the book, 75 in the
      // audiobook). One part alone marks nothing.
      if Length(Parts) >= 2 then
        for I := 0 to High(Parts) do
          if Files.IndexOf(Parts[I].FileName) >= 0 then
            Writer.AddAudioChapter(Parts[I].Title, Files.IndexOf(Parts[I].FileName), Parts[I].Start);
      // where the text and the narration disagree (WriteDifferences): in
      // the book as two lists, each place by its audio file and the time in
      // it - the readers find the clip before it
      for I := 0 to High(FDifferences) do
      begin
        K := High(Parts);
        while (K > 0) and (FDifferences[I].Time < Round(Parts[K].Offset * WHISPER_TICKS_PER_SECOND)) do
          Dec(K);
        if (K >= 0) and (Files.IndexOf(Parts[K].FileName) >= 0) then
          Writer.AddDifference(FDifferences[I].Kind, Files.IndexOf(Parts[K].FileName), Parts[K].Start +
            FDifferences[I].Time / WHISPER_TICKS_PER_SECOND - Parts[K].Offset, FDifferences[I].Words,
            FDifferences[I].Text);
      end;
      for I := 0 to High(Times) do
        Writer.AddWord(Numbers[Times[I].Word], Times[I].FileIndex, Times[I].StartTime, Times[I].EndTime);
      WriteScript(Writer, Marks, Facts, Numbers, Times, Joined);
      if (Length(Marks) > 0) and (FPlayBegins >= 0) then
      begin
        K := High(Parts);
        while (K > 0) and (FPlayBegins < Round(Parts[K].Offset * WHISPER_TICKS_PER_SECOND)) do
          Dec(K);
        if (K >= 0) and (Files.IndexOf(Parts[K].FileName) >= 0) then
          Writer.SetPlayStart(Files.IndexOf(Parts[K].FileName), Parts[K].Start + FPlayBegins /
            WHISPER_TICKS_PER_SECOND - Parts[K].Offset);
      end;
      Log(Format('Writing %s ...', [FOutFile]));
      Status('Writing the book (the audio is copied in) ...');
      Writer.SaveToFile(FOutFile);
      Report := Writer.Report;
      FSummary.Clips := Report.Clips;
      FSummary.LeftOut := Report.Skipped;
      FSummary.Upgraded := Report.Upgraded;
      if Length(Parts) >= 2 then
        FSummary.ChapterMarks := Length(Parts);
      Log(Format('Done: %d document(s), %d clip(s), %d timed word(s) left out', [Report.Documents,
        Report.Clips, Report.Skipped]));
      if Length(Parts) >= 2 then
        Log(Format('Chapter marks: %d (the recording''s parts; EpubReader steps by them when the book''s ' +
          'contents list has no chapters that are read)', [Length(Parts)]));
      if Report.Upgraded then
        Log('The book was EPUB 2: it is EPUB 3 now (overlays need it)');
      if Report.Warnings <> '' then
        Log('Warning: ' + Trim(Report.Warnings));
      FSucceeded := True;
      Progress(100);
      Status('Done');
    except
      on E: Exception do
      begin
        Log('FAILED: ' + E.Message);
        Status('Failed: ' + E.Message);
        FSummary.Error := E.Message;
      end;
    end;
  finally
    Writer.Free;
    Files.Free;
    Audio.Free;
    FF.Free;
    Book.Free;
  end;
end;

initialization
  GSleepGate := TEvent.Create(nil, True, True, '');

finalization
  FreeAndNil(GSleepGate);

end.
