{ @abstract(What EpubBuilder and BuilderConsole share about a build: the
  reference texts and the benchmarks made of them, FFmpeg, the devices by
  name, a queue file's names.)

  No window code: BuilderConsole runs on a machine without a screen.
  Taken out of uCalibration and uBuilder in zip 867, unchanged. }
unit uBuildBase;

interface

uses
  System.SysUtils,
  FFmpeg.API,
  Whisper.Types, Whisper.API;

const
  { The folder of the reference texts' files (REFERENCE_TEXTS), looked for
    beside the program and in the folders above it. }
  REFERENCE_FOLDER = 'media';
  { Folders above the program's searched for REFERENCE_FOLDER (the
    repository's root from demos/EpubBuilder/<platform>/<config>). }
  REFERENCE_LEVELS = 5;
  { Seconds at a recording's start and at its end that the diagnostics
    leave out, as a calibration does (WhisperFindSpeech's edge): Whisper
    leaves a spoken introduction or closing notice untranscribed (a
    LibriVox recording's, about 26 s), so only chapter material is timed
    and scored. }
  DIAGNOSTIC_EDGE_SECONDS = 30;

type
  { A reference text: a public-domain recording and the EPUB of the text
    it reads, both in REFERENCE_FOLDER. The program times Whisper on the
    recording and scores what it heard against the book. Only chapter
    material counts: every section of a LibriVox recording opens and
    closes with a spoken notice, so the 30 s at both ends of a section are
    never timed or scored. }
  TReferenceText = record
    { The title, for the logs and the menus. }
    Title: string;
    { The recording's file name. }
    Audio: string;
    { The book's file name (an EPUB of the text the recording reads). }
    Book: string;
    { Where both come from, for the logs. }
    Source: string;
  end;

const
  { The reference texts. Their files may change: the program names them
    only here. }
  REFERENCE_TEXTS: array[0..1] of TReferenceText = (
    (Title: 'A Scandal in Bohemia'; Audio: 'ScandalBohemia_librivox.m4b'; Book: 'A_Scandal_in_Bohemia.epub';
     Source: 'Arthur Conan Doyle; LibriVox, read by Phil Chenevert; text: Project Gutenberg 1661, its first story'),
    (Title: 'A Christmas Carol'; Audio: 'AChristmasCarol_librivox.m4b'; Book: 'A_Christmas_Carol.epub';
     Source: 'Charles Dickens; LibriVox, read by Kyle M.; text: Project Gutenberg 46'));
  { The reference text the calibration and the diagnostics use (a short
    one). The benchmark offers every one of REFERENCE_TEXTS. }
  CALIBRATION_REFERENCE = 0;
  { The reference text of Benchmark Lite (short). }
  BENCHMARK_LITE_REFERENCE = 0;
  { The reference text of Benchmark Full (long). }
  BENCHMARK_FULL_REFERENCE = 1;
  { Seconds at both ends of every part (a LibriVox section) that a
    benchmark neither times nor scores. }
  BENCH_EDGE_SECONDS = DIAGNOSTIC_EDGE_SECONDS;
  { The benchmark's Quick model (owner 2026-11-21: base, the fast one). }
  BENCH_QUICK_MODEL = 'ggml-base.bin';
  { The benchmark's Detailed model (turbo, the accurate one). }
  BENCH_DETAILED_MODEL = 'ggml-large-v3-turbo.bin';
  { The Benchmark menu's options (owner, 2026-11-22; "Short Text, Fast
    Model" since zip 239, was "Short + Fast"). }
  BENCH_NAMES: array[0..4] of string = ('Run all 4 benchmarks', 'Short Text, Fast Model',
    'Short Text, Detailed Model', 'Long Text, Fast Model', 'Long Text, Detailed Model');
  { Each option's reference text: Short = BENCHMARK_LITE_REFERENCE, Long
    = BENCHMARK_FULL_REFERENCE. }
  BENCH_REFS: array[1..4] of Integer = (BENCHMARK_LITE_REFERENCE, BENCHMARK_LITE_REFERENCE,
    BENCHMARK_FULL_REFERENCE, BENCHMARK_FULL_REFERENCE);
  { Each option's model: Detailed = BENCH_DETAILED_MODEL (turbo), Fast =
    BENCH_QUICK_MODEL (base). }
  BENCH_DETAILED: array[1..4] of Boolean = (False, True, False, True);

{ FFmpeg: from PATH / the program's folder, else from whisper.cpp's
  library folder (TWhisper's redistributable_bin).
  @returns(the library; the caller frees it)
  @raises(EFFmpegError when neither place has it) }
function OpenBuilderFFmpeg: TFFmpegLibrary;

{ The device a build with device name AName uses: the named one, or for
  '' whisper.cpp's own choice (the first GPU in ggml's list, the CPU when
  there is none).
  @returns(False when whisper.cpp is not loaded or there is no such device) }
function BuilderFindDevice(const AName: string; out ADevice: TWhisperDevice): Boolean;

{ The device of AName in words, for the logs: 'Vulkan0 - NVIDIA ...
  (GPU, Vulkan, 22.0 of 24.0 GB free)', with '' said as 'the default
  device = CUDA0 - ... (whisper.cpp takes the first GPU in its list)'.
  @returns(the text) }
function BuilderDeviceText(const AName: string): string;

{ A file of the reference texts: (macOS) the bundle's
  Contents/Resources/REFERENCE_FOLDER/AName, else REFERENCE_FOLDER/AName
  beside the program or in a folder up to REFERENCE_LEVELS above it.
  @returns('' when there is none) }
function FindReferenceFile(const AName: string): string;

{ A benchmark's score: ASeconds as H:MM:SS.mmm.
  @returns(the text) }
function BenchScore(ASeconds: Double): string;

{ A file a queue file names: a relative name (a bare file name, or
  "output/Book.epub" - either slash) is under ABase, the queue file's
  folder with its delimiter; a whole path, or '', is as it is.
  @returns(the file name) }
function QueueFilePath(const ABase, AName: string): string;

implementation

uses
  System.IOUtils, System.StrUtils,
  uDebugLog;

function OpenBuilderFFmpeg: TFFmpegLibrary;
var
  First: string;
begin
  DebugLog('FFmpeg: loading (the program''s folder / the system)');
  try
    Result := TFFmpegLibrary.Create('');
  except
    on E: EFFmpegError do
    begin
      First := E.Message;
      DebugLog('FFmpeg: ' + First + ' - trying the whisper.cpp folder');
      if not TWhisperLib.IsLoaded then
        raise;
      try
        Result := TFFmpegLibrary.Create(TWhisperLib.Instance.LibraryFolder);
      except
        on E2: EFFmpegError do
          raise EFFmpegError.Create(First + sLineBreak + E2.Message);
      end;
    end;
  end;
end;

function BuilderFindDevice(const AName: string; out ADevice: TWhisperDevice): Boolean;
var
  Lib: TWhisperLib;
  CP: TWhisperContextParams;
  Devs: TWhisperDeviceArray;
  I: Integer;
begin
  Result := False;
  ADevice := Default(TWhisperDevice);
  if not TWhisperLib.IsLoaded then
    Exit;
  Lib := TWhisperLib.Instance;
  if AName <> '' then
    Exit(Lib.FindDevice(AName, ADevice));
  // whisper.cpp's choice: with use_gpu, the GPU / IGPU at gpu_device (0:
  // the first in ggml's registry - CUDA before HIP before Vulkan)
  CP := Lib.DefaultContextParams;
  Devs := Lib.SelectableDevices;
  if CP.use_gpu then
    for I := 0 to High(Devs) do
      if Devs[I].GpuIndex = CP.gpu_device then
      begin
        ADevice := Devs[I];
        Exit(True);
      end;
  for I := 0 to High(Devs) do
    if Devs[I].DeviceType = wdtCPU then
    begin
      ADevice := Devs[I];
      Exit(True);
    end;
end;

function BuilderDeviceText(const AName: string): string;
var
  D: TWhisperDevice;
begin
  if not BuilderFindDevice(AName, D) then
    Result := IfThen(AName = '', 'the default device', AName) + ' (not in whisper.cpp''s device list)'
  else if AName = '' then
    Result := 'the default device = ' + WhisperDeviceText(D) + ' (whisper.cpp takes the first GPU in its list)'
  else
    Result := WhisperDeviceText(D);
end;

function FindReferenceFile(const AName: string): string;
var
  Dir: string;
  I: Integer;
begin
  Dir := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  {$IFDEF MACOS}
  // the bundle's Contents/Resources/media (Dir is Contents/MacOS), where
  // Deploy and tools/redist.sh deploy put them
  Result := TPath.Combine(TPath.Combine(TPath.Combine(ExtractFileDir(Dir), 'Resources'), REFERENCE_FOLDER), AName);
  if FileExists(Result) then
    Exit;
  {$ENDIF}
  for I := 0 to REFERENCE_LEVELS do
  begin
    Result := TPath.Combine(TPath.Combine(Dir, REFERENCE_FOLDER), AName);
    if FileExists(Result) then
      Exit;
    if ExtractFileDir(Dir) = Dir then
      Break;
    Dir := ExtractFileDir(Dir);
  end;
  Result := '';
end;

function BenchScore(ASeconds: Double): string;
var
  Ms: Int64;
begin
  Ms := Round(ASeconds * 1000);
  Result := Format('%d:%.2d:%.2d.%.3d', [Ms div 3600000, (Ms div 60000) mod 60, (Ms div 1000) mod 60,
    Ms mod 1000]);
end;

function QueueFilePath(const ABase, AName: string): string;
begin
  Result := AName;
  if (AName = '') or not IsRelativePath(AName) then
    Exit;
  Result := ABase + StringReplace(StringReplace(AName, '/', PathDelim, [rfReplaceAll]), '\', PathDelim,
    [rfReplaceAll]);
end;

end.
