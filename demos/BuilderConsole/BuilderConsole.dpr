{ BuilderConsole - EpubBuilder without a window: read-along EPUBs built from a
  queue file, on a machine that needs no screen (a rented Linux one with a
  fast graphics card, over SSH). The build is EpubBuilder's own.

  Usage: see README.md, or run it with nothing after its name.

  Needs, as EpubBuilder, the runtime packages EpubUnum, FFmpegAPI and
  WhisperAPI (their DCUs come from Delphi's Dcp folder); at run time
  whisper.cpp's and FFmpeg's libraries beside it (tools/redist.sh deploy) and
  a model (ggml-*.bin). }
program BuilderConsole;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.Classes,
  uDebugLog in '..\common\uDebugLog.pas',
  uVersion in '..\common\uVersion.pas',
  uMachine in '..\common\uMachine.pas',
  uEpubUnum in '..\common\uEpubUnum.pas',
  uGpuPower in '..\common\uGpuPower.pas',
  // Ctrl+C and the machine's shutting down: the parts transcribed are kept
  uQuitSignal in '..\common\uQuitSignal.pas',
  uCovers in '..\EpubBuilder\src\uCovers.pas',
  uBuildBase in '..\EpubBuilder\src\uBuildBase.pas',
  uBookStyle in '..\EpubBuilder\src\uBookStyle.pas',
  uBuildThread in '..\EpubBuilder\src\uBuildThread.pas',
  uConsoleBuild in 'src\uConsoleBuild.pas';

{ Prints the usage. }
procedure Usage;
begin
  Writeln('BuilderConsole ', VersionText, ' - read-along EPUBs built without a window');
  Writeln;
  Writeln('  BuilderConsole --queue FILE [--list]');
  Writeln('  BuilderConsole --book FILE --audio FILE [--audio FILE ...] --output FILE [--language CODE]');
  Writeln('                 [--style NAME]');
  Writeln('  BuilderConsole --check');
  Writeln;
  Writeln('  --queue FILE     builds every book of a queue saved by EpubBuilder or made by PublicRead that');
  Writeln('                   is not built yet; run it again to go on, run it twice at once to share the work');
  Writeln('  --list           says what is built, to build and missing, and builds nothing');
  Writeln('  --check          the libraries and the devices of this machine');
  Writeln;
  Writeln('  --device NAME    CUDA0, Vulkan0 ... (without it: whisper.cpp''s own choice)');
  Writeln('  --models DIR     the folder of the models (without it: "models" beside the program, or its folder)');
  Writeln('  --model NAME     any model of that folder for every book: medium.en, large-v3 ... (without it: the');
  Writeln('                   queue''s, else large-v3-turbo)');
  Writeln('  --style NAME     book or play, for every book: a play''s unread names and directions are not lit');
  Writeln('                   (without it: the queue''s, else book)');
  Writeln('  --parts N        N parts of the book at once (without it: one after another); each needs the model''s');
  Writeln('                   memory again, no more are loaded than fit');
  Writeln('  --out DIR        the folder the books go to (without it: where the queue says)');
  Writeln('  --debug FILE     every line of whisper.cpp and of the build, for a fault');
end;

var
  { The options as they were given. }
  Queue, Book, OutFile, Language, Device, Models, Model, OutDir, Style, Debug, Arg: string;
  { The audio files, in order. }
  Audio: TArray<string>;
  { --list; --check. }
  ListOnly, CheckOnly: Boolean;
  { The argument looked at; --parts. }
  I, Parts: Integer;
  { The builder. }
  Builder: TConsoleBuilder;
  { The books. }
  Jobs: TArray<TConsoleJob>;

{ The value behind the option Arg.
  @returns(it)
  @raises(Exception when there is none) }
function NextValue: string;
begin
  if I >= ParamCount then
    raise Exception.Create(Arg + ' needs something after it');
  Inc(I);
  Result := ParamStr(I);
end;

begin
  ExitCode := 1;
  if ParamCount = 0 then
  begin
    Usage;
    Exit;
  end;
  Builder := nil;
  try
    try
      I := 1;
      Parts := 1;
      ListOnly := False;
      CheckOnly := False;
      while I <= ParamCount do
      begin
        Arg := ParamStr(I);
        if Arg = '--queue' then
          Queue := NextValue
        else if Arg = '--book' then
          Book := NextValue
        else if Arg = '--audio' then
          Audio := Audio + [NextValue]
        else if Arg = '--output' then
          OutFile := NextValue
        else if Arg = '--language' then
          Language := NextValue
        else if Arg = '--device' then
          Device := NextValue
        else if Arg = '--models' then
          Models := NextValue
        else if Arg = '--model' then
          Model := NextValue
        else if Arg = '--parts' then
        begin
          Parts := StrToIntDef(NextValue, 0);
          if (Parts < 1) or (Parts > 32) then
            raise Exception.Create('--parts takes a number from 1 to 32');
        end
        else if Arg = '--style' then
          Style := NextValue
        else if Arg = '--out' then
          OutDir := NextValue
        else if Arg = '--debug' then
          Debug := NextValue
        else if Arg = '--list' then
          ListOnly := True
        else if Arg = '--check' then
          CheckOnly := True
        else if (Arg = '--no-fallback') or (Arg = '--no-dtw') then
          // the diagnostic switches: uBuildThread reads them itself
        else
          raise Exception.Create('what is ' + Arg + '? (nothing after the program''s name shows the usage)');
        Inc(I);
      end;
      if Debug <> '' then
        DebugLogOpen(ExpandFileName(Debug));
      Builder := TConsoleBuilder.Create(Models, Model, Device, OutDir);
      Builder.PartsAtOnce := Parts;
      Builder.SetStyle(Style);
      QuitSignalInstall(
        procedure(ASignal: Integer)
        begin
          Writeln('Stopping (', QuitSignalName(ASignal), ') ...');
          Flush(Output);
          Builder.Stop;
        end);
      if ListOnly and (Queue <> '') then
      begin
        Builder.List(Builder.LoadQueue(Queue));
        ExitCode := 0;
        Exit;
      end;
      if not Builder.Prepare then
        Exit;
      if CheckOnly then
        ExitCode := 0
      else if Queue <> '' then
        ExitCode := Builder.Build(Builder.LoadQueue(Queue))
      else if Book <> '' then
      begin
        Jobs := [Builder.OneJob(Book, OutFile, Language, Audio)];
        ExitCode := Builder.Build(Jobs);
      end
      else
        raise Exception.Create('nothing to do: --queue, --book or --check');
    except
      on E: Exception do
      begin
        Writeln('BuilderConsole: ', E.Message);
        ExitCode := 1;
      end;
    end;
  finally
    Builder.Free;
  end;
end.
