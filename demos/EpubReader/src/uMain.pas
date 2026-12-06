{ @abstract(Main form of EpubReader: open an EPUB, read it in a Skia view,
  and - for a book with media overlays - play its audio with the words
  highlighted as they are read.)

  The book component (EpubUnum1), the view (View1) and their events are
  set up in uMain.fmx. The sound is uPlayer's TReaderPlayer; on a desktop
  that is FFmpegAPI's TFFmpegAudioPlayer (uPlayerFFmpeg; TFFMpegAPI,
  installed separately): the book's audio file streamed by
  FFmpeg to the platform's output (WASAPI, PulseAudio), and its clock - the
  sound really being heard - picks the clip to highlight. No FFmpeg: the
  book still reads, without sound.

  No main menu (on Linux FMX's GTK menu bar shows only first letters, and
  SteamOS runs every window full screen): a tool bar of icon buttons, as
  Sprite3D's results view draws them (a TPath icon in a TButton, coloured
  by the style), and keys - P play / pause, Ctrl+O open, Ctrl+Plus /
  Ctrl+Minus text size, D dark mode; the view scrolls with the wheel, the
  arrows, Page Up / Page Down and Space. A click on a word starts the
  audio there.

  Chapters are the table of contents' entries (the reading order's
  documents when it has none): previous / next chapter, and a click in the
  contents, show the chapter AND move the audio to its first clip (played
  at once when playing, else from there on Play). Previous / next step by
  sentence or by paragraph (the drop-down), whatever the overlay's clips
  are - a word-level book has a clip per word. Previous goes back to the
  start of the sentence being read; pressed again near that start, to the
  one before. }
unit uMain;

interface

// TEpubBook.Create and CreateHeader both take a file name only: Delphi
// warns (W1029) that C++ could not tell them apart, here where the class
// is used - no C++ uses it (zip 341)
{$WARN DUPLICATE_CTOR_DTOR OFF}

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.IOUtils, System.Math,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.StdCtrls, FMX.Layouts, FMX.Platform,
  FMX.ListBox, FMX.Controls.Presentation, FMX.Objects, FMX.Menus, FMX.Edit, System.JSON,
  // TJSONArray's inline getters expand only with it (H2443)
  System.Generics.Collections,
  Epub.Zip, Epub.Layout, Epub.Book, Epub.Components, Epub.FMX, Epub.FMX.View, uDebugLog,
  // sound: the platform's player behind one class (the desktop's is
  // uPlayerFFmpeg: DCUs of TFFMpegAPI's runtime package FFmpegAPI)
  uPlayer,
  // the game pad and its menu (fields of the form)
  uSteamPad, uPadMenu,
  // Android: the books folders chosen in the system's picker, read in place
  uBookImport,
  // "Opening book" and its count over the window (zip 388)
  uProgressFrame,
  // books prepared in the background (zip 390)
  uBookPrep,
  // a TV: BookManager's books streamed, read by blocks (zip 392)
  uStreamBook,
  // what is kept of each book, held to a size; never the last space
  // (zip 397)
  uBookStore,
  // a phone: BookManager sends it books over the network (zip 355)
  uLink,
  // the version, major.minor.build (About, the log)
  uVersion,
  // About > Licences: the outside components and their licences
  uLicences,
  // Linux: the window brought back after the screen saver (a field)
  uRedraw,
  // the folders shared with EpubBuilder (SettingsFile, the books)
  uEpubUnum,
  // the cover chooser: EpubBuilder's units (thumbnails, the audio's art)
  uCovers, uCoverPick,
  // a book's chapter list, kept and read back; the background preparation's
  // job (zip 416: out of uMain)
  uChapters,
  // the library's books and EpubReader.json (zip 420: out of uMain)
  uReaderSettings,
  // BookManager's books streamed: the finder and the look (zip 427)
  uReaderStreams,
  // Get books from BookManager: the link's server, finder and state (zip 430)
  uReaderLink,
  // the link site (link.epubunum.com): this reader in its owner's account,
  // paired with the account's BookManagers without a code (zip 638)
  uLinkSite,
  // the lock screen and Control Centre (iOS; zip 439)
  uNowPlaying,
  // the desktop's Differences window (zip 552)
  uDifferences;

type
  { Whether a library's book can be read now (zip 526 - the audit's group
    1, one answer where seven places each had their own): bsHere - yes;
    bsAway - its card, drive or books folder is not there now (kept,
    faint); bsUnreachable - its BookManager or web library is not
    answering (kept, faint); bsGone - its folder was read and the book is
    not in it, or its file is not there (taken off). }
  TBookState = (bsHere, bsAway, bsUnreachable, bsGone);

  { A download the window shows (zip 536 - the audit's group 6: the dialog
    and the bar at the foot read one list; three lists of strings before). }
  TDownWatch = record
    { The book (bookmanager://... or library://...). }
    Book: string;
    { Its title. }
    Title: string;
    { Where it goes ("USB drive", "this TV" ...). }
    Place: string;
  end;

  { The reader's main form. }
  TfrmMain = class(TForm)
    { The book. }
    EpubUnum1: TEpubUnum;
    { The page view (Skia). }
    View1: TEpubView;
    { Tool bar (its buttons are made in FormCreate). }
    layTop: TLayout;
    { Title, document and playing state. }
    lblStatus: TLabel;
    { Table of contents. }
    lbToc: TListBox;
    { Between contents and page. }
    Splitter1: TSplitter;
    { Follows the audio: highlights the clip being read. }
    tmPlay: TTimer;
    { Chooses the book. }
    dlgOpen: TOpenDialog;
    { Sets up the temporary audio folder; opens a book named on the
      command line. }
    procedure FormCreate(Sender: TObject);
    { The part of the window clear of the system's bars and the screen's
      cut-outs changed (a phone, a tablet): the window's contents keep
      inside it. AInsets is what each edge loses. }
    procedure FormSafeAreaChanged(Sender: TObject; const AInsets: TRectF);
    { The touch bar's width changed: its buttons share it evenly. }
    procedure layTouchResized(Sender: TObject);
    { Touch bar: the menu (the pad's: Library, Contents, Text size ...),
      or away with it. }
    procedure btnTouchMenuClick(Sender: TObject);
    { Touch bar: a page back. }
    procedure btnTouchPageBackClick(Sender: TObject);
    { Touch bar: a page on. }
    procedure btnTouchPageOnClick(Sender: TObject);
    { An exception nothing handled: into the debug log with the library it
      happened in (DebugLogException), then shown as before. }
    procedure AppException(Sender: TObject; E: Exception);
    { The first time the window is shown: the display it is on into the
      debug log (SteamScreenText). }
    procedure FormShow(Sender: TObject);
    { The window is active again: brought back (FRedraw). }
    procedure FormActivated(Sender: TObject);
    { The window is not active any more: logged (FRedraw). }
    procedure FormDeactivated(Sender: TObject);
    {$IF Defined(ANDROID) or Defined(IOS)}
    { Android, iOS: the app is in front again (it is not ended when left) -
      the library looks for books copied in meanwhile (iOS: put in with
      the Files app or Finder, zip 404). }
    function AppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
    {$ENDIF}
    { Stops the audio and removes the temporary files. }
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    { Keys: P, Ctrl+O, Ctrl+Plus / Ctrl+Minus, D, L (Learn to read), R (say
      again), [ / ] (speed). }
    procedure FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
    { A TV: a key let go - logged the first time (TvKeyFirst), to see
      the remote's keys FMX passes on only as let go. }
    procedure FormKeyUp(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
    { Chooses and opens a book. }
    procedure btnOpenClick(Sender: TObject);
    { Previous document. }
    procedure btnPrevClick(Sender: TObject);
    { Next document. }
    procedure btnNextClick(Sender: TObject);
    { Previous sentence / paragraph (cbStep). }
    procedure btnPrevClipClick(Sender: TObject);
    { Next sentence / paragraph (cbStep). }
    procedure btnNextClipClick(Sender: TObject);
    { Word, sentence or paragraph steps: the buttons' hints. }
    procedure cbStepChange(Sender: TObject);
    { Learn to read on / off. }
    procedure btnLearnClick(Sender: TObject);
    { Speed slider moved: the player's speed, the label. }
    procedure tbSpeedChange(Sender: TObject);
    { Speed label clicked: back to 1x. }
    procedure lblSpeedClick(Sender: TObject);
    { The speed has stayed put for SPEED_SETTLE_MS: the player gets it. }
    procedure tmSpeedTimer(Sender: TObject);
    { Dark / light page and panels. }
    procedure btnDarkClick(Sender: TObject);
    { View > Graphics: Windows' graphics preference for the reader (its
      Tag), used from the next start. }
    procedure miGpuClick(Sender: TObject);
    { View > Cover of this book: ShowCoverChoice. }
    procedure miCoverClick(Sender: TObject);
    { The covers there are for book ABookFile - its own, its audiobook's
      (the m4b inside it), the Covers folder's pictures - as thumbnails;
      the one chosen becomes the library's picture of the book (the book
      file is not changed: owner, 2026-11-20, "Reader only"). The open
      book, or one selected in the library (opened for it alone, its
      package only; owner 2026-11-28 15:21: "Cover of book is for the
      selected one"; zip 447).
      @param(ABookFile  the library's entry's name; '' = none) }
    procedure ShowCoverChoice(const ABookFile: string);
    { Play / pause. }
    procedure btnPlayClick(Sender: TObject);
    { Smaller text. }
    procedure btnSmallerClick(Sender: TObject);
    { Larger text. }
    procedure btnLargerClick(Sender: TObject);
    { The book is open: contents, first document, clip map. }
    procedure EpubUnum1Open(Sender: TObject);
    { The open's next step: the frame at APercent saying AStage, then
      AProc - straight away without the frame (a desktop), else from
      tmOpenStep, so the window draws the frame first (zip 388).
      @param(APercent  the count now)
      @param(AStage  the step to come)
      @param(AProc  the step) }
    procedure OpenStep(APercent: Single; const AStage: string; AProc: TProc);
    { Runs the open's next step (OpenStep). }
    procedure tmOpenStepTimer(Sender: TObject);
    { The open, second step (after EpubUnum1Open): the chapters, the
      contents list from them, the notes menu. }
    procedure OpenChapters;
    { The open, last step: the page laid out where the book was left, the
      library away, the book remembered; the frame gone; then the book
      plays (AutoPlay, queued). }
    procedure OpenPage;
    { A book just opened plays at once (owner 2026-11-28 20:11: "the
      default action on entering a book to play automatically"; OpenPage,
      and OpenCover for the open book chosen again in the library - zip
      461): from the word it was left at (RestoreWord's FSeekClip, or where
      it was paused), else from its start -
      btnPlayClick as Play does. Not in Learn to read (Play says the unit
      again there), not when another book was opened meanwhile, the
      library is showing or it plays already.
      @param(ABook  FBookFile of the open that queued it) }
    procedure AutoPlay(const ABook: string);
    { "Opening book" shown, at 0 %, in the reader's colours.
      @param(AFileName  the book) }
    procedure ProgressStart(const AFileName: string);
    { The frame gone (done, or the open failed); the background
      preparation goes on (after its quiet time). }
    procedure ProgressFinish;
    { A progress frame in the reader's colours (dark or light).
      @param(AFrame  the frame) }
    procedure ProgressColours(AFrame: TProgressFrame);
    { "Adding books" (zip 411): shown over the library while new books
      are read in (a touch build), its count the books read of those
      found; gone when the batch is in, or when the library is not on the
      screen (reading on, the books simply appear later). Called at each
      step of the scan and when the library is shown or hidden. }
    procedure ScanFrame;
    { "Adding books" is on the screen (keys and taps wait for it). }
    function ScanFrameShowing: Boolean;
    { A touch build: the background preparation started (zip 390) - quiet
      for a while, then the library's books one by one. }
    procedure StartPrep;
    { The background's list made again (PrepNames) and given to it. }
    procedure PrepList;
    { The books still to prepare, the first next: the cover selected in the
      library; while a book is open, the books after it in the library's
      order, then the rest; else from the library's start. The open book
      and the books already prepared left out.
      @returns(the books' names) }
    function PrepNames: TArray<string>;
    { A background job is over (TBookPrep's OnDone): logged; an open
      waiting for it goes on.
      @param(AName  the book)
      @param(AOutcome  what happened)
      @param(AMessage  the exception's message)
      @param(AMs  the time it took) }
    procedure PrepDone(const AName: string; AOutcome: TBookPrepOutcome; const AMessage: string; AMs: UInt64);
    { The frame follows the job the open waits for (FJoinName). }
    procedure tmJoinTimer(Sender: TObject);
    { From OpenBook's thread: the frame's count to APercent, saying
      AStage ('' = as it was) - queued to the window's thread, and only
      for the open of ATicket (zip 389).
      @param(ATicket  FOpenTicket of that open)
      @param(APercent  the count)
      @param(AStage  the step) }
    procedure QueueOpenProgress(ATicket: Integer; APercent: Single; const AStage: string);
    { An open that failed after the book was read (in EpubUnum1Open or a
      step after it): logged, the frame and the staged page gone, no
      longer opening - so nothing stays over the window taking the keys.
      @param(AWhy  the exception's message) }
    procedure OpenAbandoned(const AWhy: string);
    { The book could not be opened. }
    procedure EpubUnum1OpenFailed(Sender: TObject; const AMessage: string);
    { A contents entry was chosen. }
    procedure lbTocChange(Sender: TObject);
    { A word was clicked: play from its clip. }
    procedure View1WordClick(Sender: TObject; AWord: Integer);
    { Another document is shown. }
    procedure View1DocumentChange(Sender: TObject);
    { The page was scrolled on past an end of its document: the next or
      the previous document of the reading order is shown (zip 339). }
    procedure View1Edge(Sender: TObject; AForward: Boolean);
    { Follows the audio. }
    procedure tmPlayTimer(Sender: TObject);
  private
    { Opens a book. }
    { Previous document of the reading order. }
    btnPrev: TButton;
    { Previous clip. }
    btnPrevClip: TButton;
    { Plays / pauses the book's audio (media overlays). }
    btnPlay: TButton;
    { Next clip. }
    btnNextClip: TButton;
    { Next document of the reading order. }
    btnNext: TButton;
    { The touch bar at the foot of the window (nil on a desktop): Menu,
      page back, sentence back, Play, sentence on, page on. Zip 321. }
    layTouch: TLayout;
    { The touch bar's buttons, left to right. }
    FTouchButtons: TArray<TButton>;
    { The touch bar's Play / pause, sentence back and sentence on. }
    btnTouchPlay, btnTouchPrevClip, btnTouchNextClip: TButton;
    { Smaller text. }
    btnSmaller: TButton;
    { Larger text. }
    btnLarger: TButton;
    { What previous / next step by: sentence (0) or paragraph (1). }
    cbStep: TComboBox;
    { Learn to read on / off (stays pressed while on). }
    btnLearn: TButton;
    { Learn to read: a green band behind the tool bar - the mode must be
      obvious at a glance (owner). }
    recLearn: TRectangle;
    { Learn to read is on: Next / Previous move, then say the unit and
      stop; a click says one word; R says the unit again. Also a way to
      proof-read a book's timings by ear. }
    FLearn: Boolean;
    { Learn to read: first word of the unit shown (and said), -1 = none. }
    FLearnFirst: Integer;
    { Learn to read: its last word. }
    FLearnLast: Integer;
    { Playing speed, SPEED_MIN .. SPEED_MAX (1 = as recorded). }
    tbSpeed: TTrackBar;
    { The speed as text ('1.0x'); a click sets 1x again. }
    lblSpeed: TLabel;
    { Applies the slider's speed once it stops moving: every change of
      speed restarts the player's feed (seek, new filter graph), so a drag
      that applied each step made the window stop responding (owner). }
    tmSpeed: TTimer;
    { The speed waiting for tmSpeed. }
    FPendingSpeed: Double;
    { Dark mode on / off. }
    btnDark: TButton;
    { Dark mode is on. }
    FDark: Boolean;
    { The library's order (Menu > Library order; saved). }
    FLibrarySort: TLibrarySort;
    { What is highlighted while reading aloud (Menu > Highlight; saved). }
    FHighUnit: THighlightUnit;
    { The phrase / sentence only up to the word being read (Menu >
      Highlight type: Trailing; saved). }
    FHighTrailing: Boolean;
    { The word over the phrase / sentence in its own colour (Menu >
      Highlight word; saved). }
    FHighWord: Boolean;
    { The book plays on when the app is left or the device locked (Menu >
      Play in the background, a phone / tablet / TV; saved; Off by default
      - owner 2026-11-28 21:21: "you can't see the highlight out of app -
      which is it's big selling point"; zip 463). }
    FPlayBackground: Boolean;
    { The phrase / sentence last highlighted (book words; FHiUnit = its
      UNIT_*, -1 = none): it is looked for again only when the read word
      leaves it (owner 15:56: "only needs to run when it changes"). }
    FHiFirst, FHiLast, FHiUnit: Integer;
    { Android: the books folders chosen in the system's picker (the
      phone's, a memory card's - owner: "they could also use sd card"),
      their addresses; saved as "booksFolders" (uBookImport). }
    FBooksTrees: TArray<string>;
    { A phone: the link BookManager sends books through - its server runs
      only while the user links (Get books from BookManager; zip 357,
      owner 17:19: "get phone to request link services as this will allow
      turning it off after link stuff done"). A paired BookManager uploads
      EPUBs into FBooksFolder. uReaderLink since zip 430 (it was FLink,
      FLinkFinder and the panel's fields); made at the first link, kept
      for the form's life (owned), nil before. }
    FReaderLink: TReaderLink;
    { A TV, an iPhone / iPad (zip 392): hears the BookManagers all the time
      and looks through them now and then - a paired one's books are
      streamed (uStreamBook); its link panel uses its finder too.
      uReaderStreams since zip 427 (it was FStreamFinder and tmStream);
      nil elsewhere. }
    FStreams: TReaderStreams;
    { The store's size chosen in the menu (MB; 0 = this device's default:
      StoreBudgetMB). Zip 397. }
    FStoreMB: Integer;
    { The store's size at the last look (bytes; -1 = not looked yet). }
    FStoreUsed: Int64;
    { Its budget then (bytes; the size chosen, less when the volume has
      less to spare; 0 = not looked yet). }
    FStoreBudget: Int64;
    { A look through the store is under way (TrimStore; one at a time). }
    FStoreBusy: Boolean;
    { Another was asked for meanwhile: once this one is over. }
    FStoreAgain: string;
    { The preparation was stopped for the store being full (logged once). }
    FStoreFullSaid: Boolean;
    { The BookManagers whose books were put in the library (their ids;
      saved as "streamSeen"): one taken off the books folders by hand is
      not put back (pairing again does). }
    FStreamSeen: TArray<string>;
    { The files Download book wrote (saved as "downloads"; zip 648): a
      desktop removes those, never its user's other files. }
    FDownloads: TArray<string>;
    { A changed list of BookManager's books waits for the library to show
      it (a menu was over it). }
    FStreamPending: Boolean;
    { The menu the link was started from (MODE_START, MODE_FOLDERS or
      MODE_MAIN):
      Cancel goes back to it ("a CANCEL that returns you to main choose
      book source menu"). }
    FLinkFrom: Integer;
    { This reader's id on the link (made once; saved as "linkId"). }
    FLinkId: string;
    { The BookManagers paired, token=id a line (saved as "linkTokens";
      zip 697 - before it token=name, changed over at the start by
      PairingsById). }
    FLinkTokens: string;
    { The name each paired BookManager was last heard by, id=name a line
      (saved as "linkNames"; zip 697): shown for one not on the network. }
    FLinkNames: string;
    { The link site (link.epubunum.com; zip 638): this reader's key there
      ('' = not made known yet; saved as "siteKey"). A SECRET: never
      logged. }
    FSiteKey: string;
    { The link site: an account has this reader (saved as
      "siteClaimed"). }
    FSiteClaimed: Boolean;
    { The link site: the tokens of FLinkTokens that came by its tickets, a
      line each (saved as "siteTokens") - what Sign out of the link site
      forgets. }
    FSiteTokens: string;
    { The link site: a call to it is in its thread (AskSite, SiteSignOut). }
    FSiteBusy: Boolean;
    { The link site: the code shown, 'ABCD-EFGH' ('' = none). }
    FSiteCode: string;
    { The link site: its page with the code in it (Open in browser). }
    FSiteUrl: string;
    { The link site: its address as shown beside the code. }
    FSiteAddress: string;
    { The link site: how long the code works, minutes (as the site said). }
    FSiteMinutes: Integer;
    { The link site: when the code stops working. }
    FSiteCodeUntil: TDateTime;
    { The link site: why it could not be asked ('' = it was, or not yet). }
    FSiteError: string;
    { The link site's panel: where Cancel goes back to (MODE_START,
      MODE_FOLDERS or MODE_MAIN, as FLinkFrom). }
    FSiteFrom: Integer;
    { What each row of the link site's panel is, as ShowSitePanel made
      them (SITE_ROW_*). }
    FSiteRows: TArray<Integer>;
    { The link site: asks every few seconds whether the code shown was
      typed (tmSiteTimer); made at the first code. }
    tmSite: TTimer;
    { A pairing by ticket is in its thread (PairByTicket; one at a time). }
    FTicketBusy: Boolean;
    { When each BookManager (its id, lower case) was last tried by ticket
      (TThread.GetTickCount64) - not again for TICKET_RETRY_MS; nil until
      the first. }
    FTicketTried: TDictionary<string, UInt64>;
    { The last pairing by ticket that did not work, for the link site's
      panel ('' = none). }
    FTicketNote: string;
    { An iPhone / iPad: BookManager's address as the user typed it (saved
      as "managerHost"; zip 409) - iOS hears no broadcast without Apple's
      multicast entitlement, so the streaming finder asks this address
      (TLinkFinder.Watch). '' = none typed yet. }
    FManagerHost: string;
    { The books the books folders held at their last listing (addresses,
      in their order), and the same for asking (ListBooksFolders). }
    FFolderBooks: TArray<string>;
    { ... }
    FFolderBookSet: TDictionary<string, Boolean>;
    { Every folder could be listed then (when one could not, its books are
      not taken for gone - FUnreadTrees says which). }
    FFolderBooksOK: Boolean;
    { About > Licences: the components (ReaderLicences). }
    FLicences: TArray<TLicenceInfo>;
    { The licence shown (index into FLicences), its pages and the page. }
    FLicence, FLicencePage: Integer;
    { The books folder shown (MODE_FOLDER; index into FBooksTrees). }
    FFolderShown: Integer;
    { ... }
    FLicencePages: TArray<string>;
    { File > Library order's items (the desktop's menu). }
    miSort: array[TLibrarySort] of TMenuItem;
    { View > Highlight's items (the desktop's menu). }
    miHigh: array[THighlightUnit] of TMenuItem;
    { View > Highlight > Trailing. }
    miHighTrailing: TMenuItem;
    { View > Highlight > Word in its own colour. }
    miHighWord: TMenuItem;
    { Chapters in reading order: their first word in Book.Words. }
    FChapterWord: TArray<Integer>;
    { Chapters: their entry in Book.Toc (-1 = a document, no contents). }
    FChapterToc: TArray<Integer>;
    { Chapters: their document. }
    FChapterDoc: TArray<Integer>;
    { Chapters: their title ('' = none: a document without contents entry). }
    FChapterTitle: TArray<string>;
    { lbToc lists the chapters (item = chapter) instead of the book's
      contents: the chapters come from the audiobook's chapter marks. }
    FTocIsChapters: Boolean;
    { Where the chapters came from (shown in the status line with "debug"). }
    FChapterSource: string;
    { lbToc's selection is being set from code (no chapter jump). }
    FSyncingToc: Boolean;
    { Clip that Play starts from after a jump while paused, -1 = none (Play
      resumes). }
    FSeekClip: Integer;
    { The layout used to find paragraphs (blocks) of words: document
      FUnitDoc's. }
    FUnitLayout: TEpubDocLayout;
    { Document of FUnitLayout, -1 = none. }
    FUnitDoc: Integer;
    { The sound (uPlayer: FFmpeg on a desktop; nil when there is none -
      FFmpeg's libraries not found, or no player for the platform yet). }
    FPlayer: TReaderPlayer;
    { Why there is no sound / it is silent ('' when all is well). }
    FSoundNote: string;
    { What RegisterOpenWith did at start-up, shown until a book opens. }
    FOpenWithNote: string;
    { The display was logged (FormShow). }
    FScreenLogged: Boolean;
    { The menu bar: File (Open, Recently Opened, Exit), View. }
    mnuMain: TMainMenu;
    {$IF Defined(LINUX) and not Defined(ANDROID)}
    { Linux: the menu bar drawn by FMX instead (mnuMain stays nil): GTK's
      native bar shows only the first letter of each item (TSteamAPI,
      docs/fmx-menu-bug-fix.md). The menu is made in code, so it is made
      on this bar directly - nothing to copy, unlike TSteamAPI's
      FmxLinuxMenu. Declared on Linux only (H2219 elsewhere). }
    mnuBar: TMenuBar;
    {$ENDIF}
    { File > Recently Opened (filled by BuildRecentMenu). }
    miRecent: TMenuItem;
    { The library: the recent books' covers, over the page (File >
      Library; shown at start-up when no book is named). }
    recLibrary: TRectangle;
    { The library's line when it has no books. }
    lblLibrary: TLabel;
    { The library's covers (Tag = index in FRecent; the first, the
      current book, is drawn large). }
    FCoverImages: TArray<TImage>;
    { The covers are in this box, which scrolls up and down: a finger on
      a phone or tablet (zip 323), the wheel, the bar or the selection on
      a desktop (zip 559 - until then a desktop's covers were in
      recLibrary, all on one screen, smaller with every book). }
    FLibScroll: TVertScrollBox;
    { A line at the library's foot: "Reading new books: 3 of 7",
      "Opening <title> ..." (hidden when there is nothing to say). }
    lblLibNote: TLabel;
    { A touch build: the library's title at its top - "Library - 12 books
      available (18 unavailable)" (owner 2026-11-27 21:06; zip 396). }
    lblLibTitle: TLabel;
    { A TV: at the title's right, how to get the menu ("Hold OK for the
      menu"). }
    lblLibHint: TLabel;
    { A phone or tablet: the Menu button at the title's right - in the
      library the bar at the foot is hidden (its player means nothing
      there; owner 2026-11-28 11:48, zip 419). nil on a desktop. }
    btnLibMenu: TButton;
    { The library's unavailable books at its last showing (logged when it
      changes). }
    FAwayWas: string;
    { New books found by ScanTranscribed and not read yet (a touch build
      reads them one at a time, the library showing meanwhile). }
    FScanQueue: TArray<string>;
    { How many books that scan found in all. }
    FScanTotal: Integer;
    { The books of FScanQueue read so far, in the order they will show:
      they go into FRecent together when the last one has been read, so
      that the library on the screen changes once and not at every book
      (zip 331). }
    FScanDone: TArray<TRecentBook>;
    { Reads the next book of FScanQueue. }
    tmScan: TTimer;
    { A book of FScanQueue is being read in its thread (zip 394: a
      streamed book's header and cover come over the network - 14 books
      took 14 s in the window's thread on the Shield, the remote not
      answered meanwhile). }
    FScanReading: Boolean;
    { That book ('' = none). }
    FScanCurrent: string;
    { Where the finger went down in FLibScroll (a tap is a press and a
      release near each other; a drag scrolls). }
    FTapAt: TPointF;
    { A touch build: a book is being read in a thread (OpenBook) and is
      not open yet. }
    FOpening: Boolean;
    { "Opening book" over the window, 0 - 100 % (a touch build; zip 388;
      nil until the first book is opened). }
    FProgress: TProgressFrame;
    { "Adding books" over the library while new books are read in (a
      touch build; zip 411; nil until it is first needed). }
    FScanProgress: TProgressFrame;
    { The open's next step (OpenStep), run by tmOpenStep - so the frame is
      drawn between the steps in the window's thread. }
    FOpenNext: TProc;
    { FOpenTicket when FOpenNext was set: another book asked for since
      drops it. }
    FOpenNextTicket: Integer;
    { Runs FOpenNext (nil until needed). }
    tmOpenStep: TTimer;
    { The chapters OpenBook's thread made (a book read in full; zip 389) -
      OpenChapters takes them; not Made otherwise. }
    FOpenChapters: TChapterList;
    { The books prepared in the background (zip 390; a touch build - nil
      elsewhere). Not freed: Shutdown leaves it to the program's end. }
    FPrep: TBookPrep;
    { A book opened while the background was preparing it: the open waits
      for that job (tmJoin shows its count) - '' when none. }
    FJoinName: string;
    { The frame follows the job FJoinName waits for. }
    tmJoin: TTimer;
    { The background's list as last given (logged when it changes). }
    FPrepListWas: string;
    { The staged open (a touch build, zip 332): a second book component
      and view, over the page, that show ONE document of a book whose
      package only has been read, while OpenBook's thread reads the rest. }
    FPreviewEpub: TEpubUnum;
    { The view of the staged open's page (child of View1, hidden when
      there is none). }
    FPreviewView: TEpubView;
    { FClipFirst and FClipLast were filled by OpenBook's thread for the
      book about to be adopted: EpubUnum1Open does not work them out again. }
    FClipsReady: Boolean;
    { Counts OpenBook's calls: a thread's book is taken only when no other
      book was asked for meanwhile. }
    FOpenTicket: Integer;
    { Opens the clicked cover's book once the click is over. }
    tmLibrary: TTimer;
    { The book tmLibrary opens (index in FRecent). }
    FLibraryOpen: Integer;
    { File > Go to Footnote (filled by BuildNotesMenu; disabled when the
      book has none). }
    miNotes: TMenuItem;
    { First word of each note of the book (miNotes' items' Tags index it). }
    FNoteWords: TArray<Integer>;
    { Debugging aids shown (File > Go to Footnote ...): "debug" in the
      settings file, false unless edited there by hand - it only hides
      what would confuse a reader. }
    FDebug: Boolean;
    { The find bar, under the tool bar (shown by Edit > Find, Ctrl+F). }
    layFind: TLayout;
    { What to find: a word, the start of a word, or several words. }
    edFind: TEdit;
    { Where the finding is: '3 of 17', 'Not found'. }
    lblFind: TLabel;
    { The query FFindHits were found for ('' = none yet). }
    FFindQuery: string;
    { First word of every match of FFindQuery, in book order. }
    FFindHits: TArray<Integer>;
    { Words in a match. }
    FFindLength: Integer;
    { The match shown, -1 = none yet. }
    FFindIndex: Integer;
    { View > Dark mode (checked when on). }
    miDark: TMenuItem;
    { View > Learn to read (checked when on). }
    miLearn: TMenuItem;
    { View > Graphics (Windows): Windows decides, power saving GPU, high
      performance GPU - TGpuPreference's order (uInhibit); nil elsewhere. }
    miGpu: array[0..2] of TMenuItem;
    { The cover chooser (thumbnails; uCoverPick). }
    FCoverPick: TCoverPicker;
    { The library: the books opened or found, the latest read first (as
      many as there are - no limit since zip 558), with their reading
      positions. File > Recently Opened lists the first RECENT_MAX of
      them. }
    FRecent: TArray<TRecentBook>;
    { The "seen" names of the settings file, as they came (lower case).
      NOT USED since zip 558: until then ScanTranscribed took a book of
      EpubBuilder's output folder in only once, so that one taken off the
      list stayed off - and a book the old limit of ten had pushed out of
      a desktop's library never came back. A book in the folders is in
      the library now, on every platform. Written back as read (an older
      build still reads it). }
    FSeen: TArray<string>;
    { The book open now ('' = none): its position is kept for it. }
    FBookFile: string;
    { Folder the audio files are extracted to. }
    FAudioFolder: string;
    { Archive path of the audio file in the player, '' when none. }
    FAudioPath: string;
    { The clip highlighted, -1 when none. }
    FClip: Integer;
    { The audio is playing. }
    FPlaying: Boolean;
    { The screen is kept on (it plays) - see uInhibit. }
    FAwake: Boolean;
    { A phone, tablet or TV: the screen is kept on now (uBookImport's
      KeepScreenOn - while a book is read aloud or the link panel is open;
      zip 413). }
    FScreenKept: Boolean;
    { The game pad through Steam Input (uSteamPad; reads nothing outside a
      Steam build). }
    FPad: TSteamPad;
    { Polls FPad. }
    tmPad: TTimer;
    { The last poll (ms), for the stick's scrolling. }
    FPadTick: UInt64;
    { The keyboard was used last on the menu, not a pad: its foot names
      keys, not the pad's buttons (SetPadKeys). }
    FPadKeys: Boolean;
    { The menu's foot has left / right's "change" (PadMenuFoot). }
    FFootChange: Boolean;
    { A TV (uBookImport.IsTelevision, zip 381): the remote drives the
      reader through PadPress (TvKey), no bar of buttons at the foot. }
    FTV: Boolean;
    { The remote's keys already logged once (TvKey: each key's first
      press is logged, so the log shows what the remote sends). }
    FTvKeysSeen: TArray<Integer>;
    { A TV: the key held down (OK, Play / Pause, Menu; 0 = none) and when
      it last came down - its repeats are not presses (zip 394). }
    FTvHeld: Word;
    { When FTvHeld last came down (TThread.GetTickCount64). }
    FTvHeldAt: UInt64;
    { The key let go last, and when: a press of it just after is not one
      (the Shield's Play / Pause came down again 0.1 s after it came up). }
    FTvLetGo: Word;
    { When FTvLetGo came up. }
    FTvLetGoAt: UInt64;
    { Reading mode Bedtime (zip 705, notes/ui-design.md 6b): the book plays
      on, every button is only a possible bookmark. Never kept - a start
      or another book is Normal. }
    FBedtime: Boolean;
    { Bedtime's book: the file its bookmarks are of (saved as "bedBook"). }
    FBedBook: string;
    { Bedtime's bookmarks, the last BED_MARKS_KEPT: "yyyy-mm-dd
      hh:nn:ss=clip" a line, the oldest first (saved as "bedMarks"). }
    FBedMarks: string;
    { When the last bookmark was kept (0 = none this Bedtime). }
    FBedLastAt: TDateTime;
    { Recall's list shown: each row's clip (zip 705). }
    FRecallClips: TArray<Integer>;
    { A TV, the library: OK came down on a cover - on its coming up the
      book opens; held TV_OK_HOLD_MS, the menu instead (owner 2026-11-27
      21:06: "There is no way to open menu on Library screen - Long Hold
      would do"; zip 396). }
    FOkWaiting: Boolean;
    { Says when OK has been held long enough (one shot). }
    tmOkHold: TTimer;
    { The pad's menu (uPadMenu). }
    FPadMenu: TPadMenu;
    { What FPadMenu shows: MODE_MAIN, MODE_CONTENTS, MODE_CONTROLS or
      MODE_BOOKS. }
    FMenuMode: Integer;
    { The books folder: the menu's Open a book lists its EPUBs (a Steam
      build: Books beside the program, on the Mac in Documents - see
      BooksFolderDefault; settings key "booksFolder" for another). }
    FBooksFolder: string;
    { The books Open a book lists, in its order. }
    FBookFiles: TArray<string>;
    { Linux (Game Mode): the window brought back after the screen saver or
      a display that was off (uRedraw). }
    FRedraw: TWindowRedraw;
    { The library's cover chosen with the pad (-1 = none yet). }
    FCoverSel: Integer;
    { Its frame. }
    recCoverSel: TRectangle;
    { First word of each clip (-1 when it has none). }
    FClipFirst: TArray<Integer>;
    { Last word of each clip. }
    FClipLast: TArray<Integer>;
    { A TV, an iPhone / iPad: closes the link panel a moment after a
      pairing (LinkAutoClose, zip 432); made at the first pairing, nil
      before. }
    tmLinkClose: TTimer;
    { What each row of the link panel is, as ShowLinkPanel made them
      (LINK_ROW_*; zip 437). }
    FLinkRows: TArray<Integer>;
    { The copy Remove the copy on this device asks about (zip 444). }
    FRemoveFile: string;
    { When the finger came down on the touch library (ms; zip 476: a tap
      opens, a hold opens the book's menu). }
    FTapTick: UInt64;
    { The book Remove the copy on this device asks about - the library's
      entry's name (zip 445). }
    FRemoveBook: string;
    { The main menu's rows as ShowPadMenu made them: the MENU_ id of each
      (zip 447 - the library's menu leaves rows out). }
    FMainRows: TArray<Integer>;
    { A phone / tablet: a key has come to the menu (a keyboard, a pad as
      keys) - its foot names keys from the next menu on; before, it shows
      none (owner 2026-11-28 16:05: "There's text at the bottom of menu
      relating to keys whether I have a keyboard or not"; zip 454). }
    FKeyUsed: Boolean;
    {$IFDEF IOS}
    { The lock screen shows the book (iOS; zip 439). }
    FNowShown: Boolean;
    { It was told playing (a rate) - else paused. }
    FNowPlaying: Boolean;
    { The place it was told (seconds) ... }
    FNowElapsed: Double;
    { ... at this tick (ms), at this rate. }
    FNowAt: UInt64;
    { The rate it was told. }
    FNowRate: Double;
    { The audio file it was told of. }
    FNowFile: string;
    {$ENDIF}
    { The library chosen in Select Library (zip 471): LIBRARY_BOOKMANAGER,
      a web library's id, LIBRARY_DOWNLOADED (zip 483); '' = none chosen
      yet (ShownLibrary). }
    FLibraryChoice: string;
    { When the web library shown was last asked for its list (tick, ms; 0 =
      not this run): again every WEB_LOOK_MS until it answers. }
    FWebAskedAt: UInt64;
    { The menu Select Library was opened from (MODE_MAIN, MODE_START,
      Android's MODE_FOLDERS - zip 480): its Back goes there. }
    FLibraryFrom: Integer;
    { The link panel was opened (a TV, an iPhone / iPad) while no paired
      BookManager was on the network: it closes by itself once one is
      (zip 477, LinkCloseWhenUp). }
    FLinkAwaitsManager: Boolean;
    { The books folders (Android's SAF trees) that could not be read the
      last time the library listed them - a memory card or USB drive taken
      out (zip 492): their books are kept, faint ("Unavailable"), and the
      Books folders menu says "not there". }
    FAwayTrees: TArray<string>;
    { Android: the Books folder Download book last wrote to ("downloadTo"
      in EpubReader.json; '' = the built-in one) - chosen first the next
      time (zip 501, owner 2026-11-30 12:41: "Remember last download
      location and make that the default answer"). }
    FDownloadTo: string;
    { The book Download to is asked for (zip 501). }
    FDownloadBook: string;
    { Download to's rows: the Books folders it offers (zip 501). }
    FDownloadPlaces: TArray<string>;
    { A TV: the remote's picture shown briefly at a press (zip 507, owner
      2026-11-30 13:19: the Fire TV remote's pictures, art/remotes/, on
      every TV for now) - its box, picture, words and timer; made at the
      first press. }
    FRemoteBox: TRectangle;
    { ... }
    FRemoteImage: TImage;
    { ... }
    FRemoteText: TLabel;
    { ... }
    FRemoteTimer: TTimer;
    { The picture FRemoteImage holds (a button's name, '' = none yet). }
    FRemoteShown: string;
    { The first picture's load logged (or its being missing). }
    FRemoteLogged: Boolean;
    { What TvKey made of the last key (PAD_ACTIONS' name or its own
      words) - the press picture's words. }
    FTvWhat: string;
    { A TV: the Remote page shows (zip 509) - its picture follows the row
      selected, and no press picture is shown over it. }
    FRemoteHelp: Boolean;
    { The Remote page's rows' pictures ('' = idle). }
    FRemoteHelpPics: TArray<string>;
    { A TV: the remote's picture at each press (zip 507; "remotePresses"
      in EpubReader.json, On unless turned off on the Remote page). }
    FRemotePresses: Boolean;
    { Settings > Controls with the keyboard and mouse (zip 621): a drawn
      keyboard and mouse on the left of the rows, the selected row's keys
      lit (uReaderInput's READER_KEYBOARD) - the box, a shape per key and
      its name (both in READER_KEYBOARD's order), and the timer that
      follows the row selected; made at the first showing. }
    FKeysBox: TRectangle;
    { ... }
    FKeysCaps: TArray<TRectangle>;
    { ... }
    FKeysNames: TArray<TLabel>;
    { ... }
    FKeysTimer: TTimer;
    { The keyboard page shows (its picture follows its rows). }
    FKeysHelp: Boolean;
    { The keyboard page's rows' lit parts (READER_CONTROLS' Lit). }
    FKeysLit: TArray<string>;
    { The row and the window size the picture was last drawn for. }
    FKeysDrawn: Integer;
    { ... }
    FKeysDrawnW: Integer;
    { ... }
    FKeysDrawnH: Integer;
    { Settings > Controls with a pad (zip 622): the pad's picture on the
      left of the rows, the selected row's button pressed and lit
      (tools/render_pad.py's PNGs) - its box, picture and timer; made at
      the first showing. }
    FPadPicBox: TRectangle;
    { ... }
    FPadPicImage: TImage;
    { ... }
    FPadPicTimer: TTimer;
    { The pad page shows its picture. }
    FPadPicHelp: Boolean;
    { The model shown ('xbox', 'ps5', 'steam'). }
    FPadPicModel: string;
    { Each row's pictures' names, separated by spaces (two: shown in turn). }
    FPadPicRows: TArray<string>;
    { The file FPadPicImage holds. }
    FPadPicShown: string;
    { Where the pictures are ('' = not looked for yet; see PadPicFolder). }
    FPadPicFolder: string;
    { The pad the Controls page was made for (its name and model; '' = the
      page is not a pad's): another pad used while it is open makes it
      again for that one (zip 633). }
    FControlsPad: string;
    { The downloads' bar at the window's foot (zip 512, owner 2026-11-30
      14:03: "when you start a copy the dialog should close ... and a
      progress bar should be shown") - its box, words, track and fill;
      made at the first download. }
    FDownBox: TRectangle;
    { ... }
    FDownText: TLabel;
    { ... }
    FDownTrack: TRectangle;
    { ... }
    FDownFill: TRectangle;
    { Asks how far the downloads have come (DOWNLOAD_TICK_MS). }
    FDownTimer: TTimer;
    { The downloads being shown - in the dialog (FDownFrameBook's) and
      the bar at the foot (the others). }
    FDownWatches: TArray<TDownWatch>;
    { The download's dialog: the progress frame with Cancel (zip 514, owner
      14:15: "A Dialog would be nicer with progress bar ... it could also
      have a Cancel button (and tidy up if pressed)"); Back hides it - the
      bar at the foot goes on. }
    FDownFrame: TProgressFrame;
    { The book FDownFrame shows ('' = none). }
    FDownFrameBook: string;
    { Every folder (a books folder, a BookManager, a web library) that
      could not be listed the last time (ListBooksFolders, zip 517): only
      ITS books are not taken for gone - zip 492's one flag kept every
      book of every folder while any one was away (a memory card taken out
      long ago kept deleted books in Downloaded). }
    FUnreadTrees: TArray<string>;
    { TThread.GetTickCount of the last RefreshBooks (zip 535; 0 = none):
      the app coming back in front within LIBRARY_FRESH_MS of it lists
      nothing again. }
    FLibraryRefreshed: Cardinal;
    { View > Differences... (zip 552; hidden on phones and tablets): on
      when the book has places where its text and narration disagree. }
    miDifferences: TMenuItem;
    { The Differences window open (nil = none; owned by the form). }
    FDiffForm: TDifferencesForm;
    { The book the Differences window was made for: a row of another book
      goes nowhere. }
    FDiffBook: string;
    { Its places' words (TEpubBook.DifferenceWords). }
    FDiffWords: TEpubWordIndexArray;
    { Select library > BookManager was chosen with no paired BookManager
      on the network and none of its books known (zip 560): the library
      shown stays as it was and the link panel opens; BookManager becomes
      the library shown once one is paired or comes (LinkPairedHere,
      LinkCloseWhenUp). Cancel, or the link ending, forgets it. }
    FLibraryPending: Boolean;
    { The library DrawLibrary drew last (zip 689): another one shown has
      its first cover chosen. }
    FDrawnLibrary: string;
    { A desktop's window (zip 562): the library's own bar, where the
      reading tool bar (layTop) is while a page shows - the library's
      name and count, Back to the book, Select library, Open a book, the
      order. Nil in a touch build; never shown in Big Picture. }
    layLibBar: TLayout;
    { The reading tool bar's first button: the library (zip 562 - File >
      Library is gone). }
    btnLibrary: TButton;
    { The library's bar: Select library. }
    btnLibSelect: TButton;
    { The library's bar: Open a book (a file). }
    btnLibOpen: TButton;
    { The library's bar: the library's order. }
    cbLibSort: TComboBox;
    { The library's bar: "BookManager - 24 books available". }
    lblLibBarTitle: TLabel;
    { When the library was built (TThread.GetTickCount64): for
      LIB_LOOK_MS after it an empty BookManager library says "Looking for
      BookManager" - not yet "none is heard" (zip 562). }
    FStartedAt: UInt64;
    { Draws the empty library again once LIB_LOOK_MS is over. }
    tmLibLook: TTimer;
    { The clock (zip 647): the time at the library's top and at the
      page's foot (Big Picture, a TV), the book's title and author at the
      page's foot (every reader) - asked four times a second, drawn when
      the second changes. }
    tmClock: TTimer;
    { The time at the right of the library's title (zip 647; Big Picture,
      a TV). }
    lblLibClock: TLabel;
    { Covers drawn with the spinner the last time the library was drawn:
      books whose state is not sure yet (MarkChecking; zip 569). }
    FLibChecking: Integer;
    { The library leaves out the books that cannot be read now - a
      BookManager's that is not on the network, a card's or drive's that
      is out (the menu's Show unavailable books: Off; zip 583). False: they
      are shown, faint, "Unavailable" - as before. }
    FHideUnavailable: Boolean;
    { The submenu the main menu shows (MODE_MAIN; zip 587): the MENU_
      number of the row that opened it + 1; 0 = the menu's own rows. }
    FSubRow: Integer;
    { ShowPadMenu keeps FSubRow though the menu is not showing (SelectMain
      opening the list a row is in). }
    FSubKeep: Boolean;
    { The library's columns as the user set them (Settings' Columns; zip
      595): LIB_COLS_MIN .. LIB_COLS_MAX; 0 = Auto, the screen's rule. }
    FLibColumns: Integer;
    { The current book's cover is one tile like the others (Settings'
      Current book larger: Off; zip 595). False: 2 x 2 tiles, as before. }
    FLibPlain: Boolean;
    { macOS, Big Picture: how often the window was found not full screen
      and made so (tmPadTimer; PAD_FULL_TRIES = left alone). Zip 596. }
    FFullTries: Integer;
    { The last such look (ms). }
    FFullTick: UInt64;
    { How often the window, full screen once, was found out of it again
      and the tries begun anew (PAD_FULL_ROUNDS at most; zip 597). }
    FFullRounds: Integer;
    { The page's font family as the user set it (Settings' Font; zip
      598); '' = the device's default. Not EPUBREADER_FONT's. }
    FReadFont: string;
    { A book with NO sound: the word its reading place is at - the
      sentence lit by the pad's steps (TextMove; zip 610); -1 = none yet. }
    FTextWord: Integer;
    { A desktop build's library dragged by the finger or the mouse (zip
      665): the button is down on a cover or the box under them. }
    FLibDragDown: Boolean;
    { It moved past TAP_SLOP: a drag - the click that ends it opens no
      book. Set at each press. }
    FLibDragged: Boolean;
    { Where the press was, in the form's own units (a cover moves with
      the scroll: its own units would too). }
    FLibDragFrom: Single;
    { The scroll's top at the press. }
    FLibDragTop: Single;
    { The storage places in their order of use (zip 669 - notes/
      ui-design.md 3, "Storage - a general rule"), as kept ("storage") and
      merged with the drives found when the Storage page opens. }
    FStorePlaces: TArray<TStorePlace>;
    { The place whose page is open (MODE_STORE_PLACE, MODE_STORE_CLEAR). }
    FStorePlace: Integer;
    { The Storage page's rows: a place's index, STORE_ROW_INDEXES or
      STORE_ROW_BACK. }
    FStoreRows: TArray<Integer>;
    { A place's page's rows: PLACE_ROW_*. }
    FPlaceRows: TArray<Integer>;
    { Other drives' rows: the places' indexes, -1 = Back (zip 676). }
    FStoreOthers: TArray<Integer>;
    { Where each paired BookManager was last reached, id=host:port a line
      (zip 671; settings "linkHosts"): FStreams asks there for /info. }
    FLinkHosts: string;
    { Look on this network as last told (the link panel's; zip 673). }
    FScanNote: string;
    { The link panel's rows' BookManager ids (LINK_ROW_MANAGER; '' for
      the others), as FLinkRows (zip 675). }
    FLinkRowIds: TArray<string>;
    { The unpaired BookManager whose box the link panel shows ('' = the
      list; zip 675). }
    FLinkPairId: string;
    { Download to's places (a desktop, iOS - zip 682): those the book fits,
      as FDownloadPlaces' rows. }
    FDownloadTargets: TArray<TStoreTarget>;
    { Move to... (zip 685): the book. }
    FMoveBook: string;
    { Its file. }
    FMoveFile: string;
    { The places offered. }
    FMoveTargets: TArray<TStoreTarget>;
    { Its box while it is copied (nil until the first move). }
    FMoveFrame: TProgressFrame;
    { Cancel asked (read by the copy's thread). }
    FMoveCancel: Boolean;
    { Steam's Exit Game (SIGTERM) or the system shutting down: the window's
      own close (FormClose: the place, the settings) - quick, nothing to
      wait for.
      @param(ASignal  the signal's number) }
    procedure QuitSignalled(ASignal: Integer);
    { The pad: Steam Input with EpubReader's manifest (written beside the
      settings from uReaderInput), the menu, the poll. }
    procedure StartPad;
    { Into the log: the app's folder on each storage volume and its free
      space (uBookImport.StorageFolders; Android only - zip 381, the TV's
      storage and a USB drive's). }
    procedure LogStorage;
    { Reads the pad: presses to PadPress, the stick scrolls the page. }
    procedure tmPadTimer(Sender: TObject);
    { What a pad button does where the reader is (menu, library, page).
      @param(AButton  PAD_UP .. PAD_LIBRARY) }
    procedure PadPress(AButton: Integer);
    { A TV: a remote's key, from FormKeyDown - the D-pad, OK, Menu and
      Play / Pause onto the pad's actions (PadPress); Back is left to
      FormKeyDown (vkHardwareBack). OK on the page opens the menu, Up
      from the library's top row too (zip 383: the Shield's remote has
      no Menu key an app gets); Play / Pause plays on the page only.
      Each key's first press is logged, the keys not used too.
      @param(AKey  the key)
      @param(AKeyChar  its character)
      @returns(the key was used) }
    function TvKey(AKey: Word; AKeyChar: WideChar): Boolean;
    { A TV: key AKey / AKeyChar (pressed, or AUp: let go) is seen for the
      first time - its line goes into the log once.
      @param(AKey  the key)
      @param(AKeyChar  its character)
      @param(AUp  let go, not pressed)
      @returns(the first time) }
    function TvKeyFirst(AKey: Word; AKeyChar: WideChar; AUp: Boolean): Boolean;
    { A TV: AKey coming down is not a press - a held key's repeat, or the
      same key again just after it came up (owner 2026-11-27 20:39: ONE
      press of Play / Pause played, stopped and played). OK, Play / Pause,
      Menu and Back (zip 395) only: the D-pad's repeats scroll; "again
      just after" for Play / Pause only. Logged.
      @param(AKey  the key)
      @returns(ignore it) }
    function TvKeyIgnored(AKey: Word): Boolean;
    { OK held TV_OK_HOLD_MS in the library: the menu (FOkWaiting). }
    procedure tmOkHoldTimer(Sender: TObject);
    { A main menu row that means nothing here - no book open, or the
      library showing (owner 2026-11-27 21:06: "Not all menu options are
      applicable from main menu so those that make no sense should be
      disabled"; zip 396): faded, and choosing it does nothing.
      @param(AIndex  MENU_...)
      @returns(off) }
    function MenuRowOff(AIndex: Integer): Boolean;
    { A TV: the remote's OK (Android's DPAD_CENTER) and Menu made FMX's
      Enter and Menu (vkApps) keys through IFMXKeyMappingService, what
      was there before logged (zip 382: neither reached FormKeyDown). }
    procedure TvKeyMappings;
    { The pad's main menu. }
    procedure ShowPadMenu;
    { The pad's contents list (the panel's entries). }
    procedure ShowContentsMenu;
    { The pad's controls: Steam's picture of each control and what it
      does. }
    procedure ShowControlsMenu;
    { Open a book: the EPUBs in the books folder (and its folders). }
    procedure ShowBooksMenu;
    { No books yet (a phone, zip 341): a box like the menu offering a
      link to BookManager or books from the phone's own storage. }
    procedure ShowStartMenu;
    { The library on a phone, empty, with nothing showing over it (a menu
      closed, a note's OK): ShowStartMenu - without a book there is
      nothing else to do (owner, zip 345). }
    procedure OfferBooksIfEmpty;
    { A phone: the library's books whose file is gone (deleted with a file
      manager, over USB) are taken off it - the books folder is the
      library there; the open book too, closed (zip 345). }
    procedure DropMissingBooks;
    { A note in the menu's box, with OK. }
    procedure ShowNote(const ATitle, AText: string);
    { A phone: starts the link (BookManager finds this reader and sends it
      books) and shows its panel. An iPhone / iPad looked for BookManager's
      address first - only when no BookManager is heard
      (Bonjour finds it, zip 435); an address typed that it does not
      answer at is forgotten then. }
    procedure StartLink;
    { StartLink's work: the link's server, the finder, the panel (Android,
      iOS). }
    procedure StartLinkServer;
    {$IFDEF IOS}
    { BookManager's typed address kept, and asked by the streaming finder
      from now on (SetManagerHost('') stops that). Nothing types one since
      zip 673 (Look on this network); an iPhone / iPad's typed before is
      still asked, and forgotten when BookManager answers elsewhere. iOS
      only (its only caller; H2219 elsewhere). }
    procedure SetManagerHost(const AHost: string);
    {$ENDIF}
    { FStreams' watch note changed: the link panel shown again with it. }
    procedure StreamWatchShown;
    { BookManager can send books here / be streamed from (Android, iOS).
      @returns(the answer) }
    function LinkSupported: Boolean;
    { What this device is called in the panel's sentences: 'TV', 'iPad',
      'iPhone' or 'phone'.
      @returns(the word) }
    function DeviceWord: string;
    { Ends the link (Done, the app left, closing). }
    procedure StopLink(const AWhy: string);
    { A phone, tablet or TV: the screen kept on while a book is read aloud
      (owner 2026-11-28: the iPad's screen went off and the text with it
      while the audio played on) or while the link panel is open; the
      system's own timeout otherwise. Called when either changes. }
    procedure UpdateScreenOn;
    { The panel's Cancel (and Back): the link ends, the menu it was started
      from shows again. }
    procedure LinkCancel;
    { The link panel: where the link is, the code, the book being
      received, Done (and Refuse with a code). }
    procedure ShowLinkPanel;
    { This reader's id on the link (FLinkId) made, once, and saved. }
    procedure EnsureLinkId;
    { A BookManager is paired: FLinkTokens has a token line.
      @returns(the answer) }
    function LinkPaired: Boolean;
    { Select library > BookManager with nothing of a BookManager to show
      (zip 638 - code-only linking, Link-protocol 6b): none paired, the
      link site's panel first (its code; the 6-digit code its second
      row); one paired, the link panel as before (StartLink). }
    procedure StartPairing;
    { The link site's panel: the code to type at link.epubunum.com (or
      that this reader is in an account, or why the site could not be
      asked), Pair with a 6-digit code, Cancel. }
    procedure ShowSitePanel;
    { Asks the link site in a thread: this reader made known (once),
      whether an account has it, and (AWantCode, not in one) a code to
      show. SiteAnswered then, in the window's thread.
      @param(AWantCode  a new code wanted) }
    procedure AskSite(AWantCode: Boolean);
    { AskSite's answer (the window's thread): the key kept, the account's
      state, the code shown.
      @param(AKey  the key ('' = none made))
      @param(AAgain  the site had forgotten this reader: made known again)
      @param(AClaimed  an account has this reader)
      @param(ACode  the code to show (its Code '' = none asked))
      @param(AError  why the site could not be asked ('' = it was)) }
    procedure SiteAnswered(const AKey: string; AAgain, AClaimed: Boolean; const ACode: TLinkSiteCode;
      const AError: string);
    { tmSite: the code typed yet? (AskSite without a code) - or run out. }
    procedure tmSiteTimer(Sender: TObject);
    { The code forgotten, no more asking. }
    procedure SiteStop;
    { A row of the link site's panel chosen.
      @param(AIndex  the row) }
    procedure SiteRowChosen(AIndex: Integer);
    { The link site's panel closed (Cancel, Done, Back): back to where it
      was opened from; the library shown stays (FLibraryPending ends).
      @param(AWhy  for the log) }
    procedure SiteCancel(const AWhy: string);
    { Settings > Sign out of the link site: what it does, Sign out / Keep. }
    procedure ShowSignOut;
    { Sign out: release.php in a thread, SiteSignedOut then. }
    procedure SiteSignOut;
    { SiteSignOut's answer (the window's thread): out of the account here,
      the pairings made by its tickets forgotten - unless the site was not
      reached (nothing changed then).
      @param(AReached  the site was reached (its answer, good or not))
      @param(AError  what the site or the network said ('' = signed out)) }
    procedure SiteSignedOut(AReached: Boolean; const AError: string);
    { The pairings made by the link site's tickets (FSiteTokens) taken out
      of FLinkTokens; FSiteTokens emptied.
      @returns(how many were taken out) }
    function ForgetSiteTokens: Integer;
    { FStreams' OnUnpaired (zip 639): a BookManager heard that this reader
      is not paired with - paired by a ticket of the link site when this
      reader is in an account (each BookManager once per TICKET_RETRY_MS).
      @param(AId  its id (the one the site knows it by))
      @param(AName  its name ("BookManager on PC"))
      @param(AHost  its address)
      @param(APort  its port) }
    procedure StreamUnpaired(const AId, AName, AHost: string; APort: Integer);
    { Pairs with the BookManager AId by a ticket, in a thread: /info says
      it takes tickets, the site gives one, /pair/ticket gives the token.
      TicketPaired then, in the window's thread.
      @param(AId  its id)
      @param(AName  its name)
      @param(AHost  its address)
      @param(APort  its port) }
    procedure PairByTicket(const AId, AName, AHost: string; APort: Integer);
    { PairByTicket's answer: the token kept for AId (FLinkTokens, and
      FSiteTokens - Sign out forgets it), its books streamed; the link
      site's panel, if shown, closes and BookManager is the library shown.
      @param(AId  its id)
      @param(AName  its name)
      @param(AToken  the token ('' = not paired))
      @param(AError  why not ('' = paired)) }
    procedure TicketPaired(const AId, AName, AToken, AError: string);
    { The streaming finder's change: the link's BookManagers answered
      directly (FReaderLink's, while it runs). }
    procedure LinkFinderChange(Sender: TObject);
    { The link's server runs (FReaderLink started, not stopped).
      @returns(the answer) }
    function LinkRunning: Boolean;
    { FReaderLink's OnRefresh: the panel shown again if it is showing. }
    procedure LinkRefresh;
    { FReaderLink's OnTokens: a pairing - the tokens kept (FLinkTokens,
      saved). }
    procedure LinkTokensChanged(const AText: string);
    { FReaderLink's OnPaired: a TV streams the BookManager AId from now
      on - all its books in the library (one taken off by hand comes back
      on pairing), and the panel says so; it closes by itself a moment
      later (tmLinkClose, zip 432).
      @param(AId  its id (its name: a BookManager from before zip 697))
      @param(AName  its name) }
    procedure LinkPairedHere(const AId, AName: string);
    { Reading mode's list (zip 705): Normal, Learning, Bedtime, Recall -
      the mode in use marked. }
    procedure ShowReadModes;
    { Recall's list (zip 705): the open book's Bedtime bookmarks, the
      newest first, each its time and chapter. }
    procedure ShowRecall;
    { Sets the reading mode: 0 Normal, 1 Learning (Learn to read), 2
      Bedtime (its bookmarks begun again).
      @param(AMode  the mode) }
    procedure SetReadMode(AMode: Integer);
    { Bedtime, on the page: a press is a possible bookmark (zip 705) - kept
      at the clip lit now, unless the last was kept less than
      BED_MARK_GAP_S ago; the BED_MARKS_KEPT newest kept, saved at once.
      @param(AWhat  the press, for the log) }
    procedure BedMark(const AWhat: string);
    { Bedtime is on and its page is what the presses reach (a book open,
      its page shown, no menu or box over it).
      @returns(the answer) }
    function BedtimeOnPage: Boolean;
    { FReaderLink's OnReceived: a book arrived - the library shows it now
      (behind the panel; with a book open, the next time it shows). }
    procedure LinkBookReceived(const AText: string);
    { BookManager closed (its goodbye, by a call or on the network): the
      link ends, the panel closes (zip 371). }
    procedure LinkBye(const AText: string);
    { The store's size here (MB): FStoreMB, else STORE_TV_MB on a TV,
      STORE_PHONE_MB on a phone, STORE_DESKTOP_MB on a computer (zip 397).
      @returns(MB) }
    function StoreBudgetMB: Integer;
    { Looks through the store in a thread and makes it fit its budget
      (uBookStore: books no longer in the library, then never opened, then
      opened longest ago make way; the open book, the one being prepared
      and the STORE_KEEP_OPENED opened last never) - logged, then StoreDone.
      @param(AWhy  what asked, for the log ('start' logs what the store
        is made of)) }
    procedure TrimStore(const AWhy: string);
    { TrimStore's end, in the window's thread.
      @param(AScan  the store before)
      @param(AGone  the books that made way)
      @param(AFreed  their bytes)
      @param(ABudget  the budget used)
      @param(AFree  the volume's free bytes)
      @param(AWhy  what asked) }
    procedure StoreDone(const AScan: TStoreScan; const AGone: TArray<string>; AFreed, ABudget, AFree: Int64;
      const AWhy: string);
    { The store has no room for more prepared books (the preparation stops;
      an open still makes way). }
    function StoreFull: Boolean;
    { The store's size one step up or down the menu's sizes (round), kept;
      the store made to fit it.
      @param(ADelta  +1 / -1) }
    procedure StepStore(ADelta: Integer);
    { A book was opened: counted and its time kept (FRecent; zip 397). }
    procedure NoteOpened;
    { A TV (zip 392): starts hearing the BookManagers - a paired one's books
      are in the library, streamed. }
    procedure StartStreaming;
    { One library book, two places (owner 2026-11-27 21:47 - BookManager's
      books, then the same set in a books folder on the TV's USB drive:
      "zero books are available ... Local books are obviously more
      reliable than network ones. If local becomes unavailable but network
      makes it available then the transient copy is available again"; zip
      399): each book of the library (one entry a file name, as before) is
      read from the copy there now - a books folder's (the device's own)
      before BookManager's; its place, index, cover and counts stay (all
      kept by the file name). The open book is left as it is. After
      ListBooksFolders. }
    procedure RehomeBooks;
    { A library cover marked as a book that cannot be read now: a dark
      shade over it and "Unavailable" in its middle (zips 401, 402).
      @param(AImg  the cover) }
    procedure MarkUnavailable(AImg: TImage);
    { The name of the books folder AName is in ('its books folder' when
      none says so).
      @param(AName  a book)
      @returns(the folder's name) }
    function BookFolderOf(const AName: string): string;
    { FStreams' OnTokens: the BookManagers paired, token=id a line.
      @returns(FLinkTokens) }
    function StreamTokens: string;
    { FStreams' OnTokenOf (zip 649): the token of the BookManager AId - by
      its id only since zip 697 (a name is anybody's: book-server.md 6.1);
      the last pairing's when there are several. AName is kept as the name
      it is shown by (FLinkNames) when it is not that already.
      @param(AId  its id)
      @param(AName  its name now)
      @returns(the token, '' = not paired) }
    function StreamTokenOf(const AId, AName: string): string;
    { At the start (zip 697): FLinkTokens made token=id lines - a
      token=name line of a build before becomes token=id where the old
      "linkIds" knew its id; one whose id was never learnt is dropped (the
      owner 2026-12-06 17:00: "Devices can start from scratch when we
      update them" - that BookManager pairs again).
      @param(AOldIds  the old "linkIds", id=token a line) }
    procedure PairingsById(const AOldIds: string);
    { FStreams' OnAdopt: the paired BookManager AId is on the network - its
      books folder ATree into the library when it is not there.
      @returns(@false when it was taken off the books folders by hand) }
    function StreamAdopt(const AId, AName, AHost: string; APort: Integer; const ATree: string): Boolean;
    { FStreams' OnBack: ATree's BookManager came back - its books that
      failed while it was away are tried again. }
    procedure StreamBack(const ATree: string);
    { FStreams' OnUpChanged: a paired BookManager came or went - the books
      of one back prepared again, the library shows who is there. }
    procedure StreamUpChanged;
    { FStreams' OnLooked: a timed look is over - a list waiting for the
      library shown now if it can be. }
    procedure StreamLooked;
    { FStreams' OnProved (zip 690): a BookManager's proof came - the link
      panel and the library show where it stands. }
    procedure StreamProved;
    { A BookManager's books changed, or it came or went: the library shows
      it (later when a menu is over it). }
    procedure StreamListChanged;
    { About: the version, when and from what it was built, the copyright
      and the libraries' licences, in the menu's box (zip 343). }
    procedure ShowAbout;
    { Help > About (a desktop's menu): ShowAbout. }
    procedure miAboutClick(Sender: TObject);
    { About > Licences: the outside components of this build
      (uLicences), the one shown last selected (AIndex). }
    procedure ShowLicencesMenu(AIndex: Integer);
    { Component AIndex's licence, page APage (Next page / Back). }
    procedure ShowLicence(AIndex, APage: Integer);
    { The system's folder picker (Android): the books folder chosen - its
      books and its folders' read where they are, the library shows them
      (zip 346; zip 341 copied single files). }
    procedure ChooseBooksFolder;
    { The books folders listed (FFolderBooks): before the library takes
      gone books off and takes new ones in. }
    procedure ListBooksFolders;
    { Menu > Books folders (Android): the folders chosen (one chosen: what
      to do with it), "Add a folder" (the phone's storage or the memory
      card) and Back. }
    procedure ShowFoldersMenu;
    { Books folder AIndex (FBooksTrees): take it off, or keep it. }
    procedure ShowFolder(AIndex: Integer);
    { Books folder AIndex taken off: its books leave the library (they
      stay where they are), Android forgets its permission. }
    procedure RemoveBooksFolder(AIndex: Integer);
    { Row AIndex of the main menu's value as it reads now (text size,
      speed, on / off).
      @param(AIndex  MENU_RESUME .. MENU_ABOUT)
      @returns(the value; '' for none) }
    function PadMenuValue(AIndex: Integer): string;
    { The hints at the foot of the menu: the pad's own names for choose,
      back and change (the keys without a pad).
      @param(AChange  with left / right's "change")
      @returns(the line) }
    function PadMenuFoot(AChange: Boolean): string;
    { The foot's hints for the pad in hand - Steam's pictures of its
      controls (their names without pictures) - or for the keys (AKeys;
      uReaderInput's table): choose, back, and with FFootChange left /
      right's change (owner's standing rule, 2026-11-22: a PlayStation pad
      has no A or B).
      @returns(the hints) }
    function PadFootHints(AKeys: Boolean): TArray<TPadHint>;
    { The foot of the menu shown drawn as hints (after each Show, and when
      the other way of control is used). }
    procedure RefreshPadFoot;
    { The pad (False) or the keyboard (True) was used on the menu: its foot
      goes over to that one's buttons or keys. }
    procedure SetPadKeys(AKeys: Boolean);
    { The colours of the pad's menu for the theme. }
    procedure PadMenuColors;
    { A menu row chosen (pad or click).
      @param(Sender  the menu)
      @param(AIndex  the row) }
    procedure PadMenuChoose(Sender: TObject; AIndex: Integer);
    { The menu closed by a click beside it. }
    procedure PadMenuClose(Sender: TObject);
    { Left / right on a menu row with a value (text size, speed).
      @param(ADelta  -1 or 1) }
    procedure PadMenuStep(ADelta: Integer);
    { The library's pad choice moved to the nearest cover that way.
      @param(ADX  -1, 0, 1)
      @param(ADY  -1, 0, 1) }
    procedure MoveCover(ADX, ADY: Integer);
    { FCoverSel's frame placed (or hidden). }
    procedure ShowCoverSelection;
    { Opens AFileName. }
    procedure OpenBook(const AFileName: string);
    { Plays from the start of clip AClip. }
    procedure StartClip(AClip: Integer);
    { Stops the audio (the highlight stays). }
    procedure StopPlaying;
    { First clip of document ADoc, -1 when none. }
    function FirstClipOfDocument(ADoc: Integer): Integer;
    { The clip reading word AWord, -1 when none. }
    function ClipOfWord(AWord: Integer): Integer;
    { Enables the buttons and writes the status. }
    procedure UpdateControls;
    { The chapters as BuildChapters left them at the last opening of this
      book, from the file beside its index - only for a book that came
      from its index (it is the same book then) and when the file is not
      older than the index.
      @returns(@false when they have to be built) }
    function LoadChapters: Boolean;
    { Keeps what BuildChapters made, beside the book's index (nothing when
      the book has no index). }
    procedure SaveChapters;
    { Makes the tool bar's buttons. }
    procedure BuildToolBar;
    { Makes the touch bar (a phone, a tablet). }
    procedure BuildTouchBar;
    { A tap on Text size or Speed in the menu, where there is no left /
      right: one step up (ADelta 1), and from the top round to the bottom;
      on the value's arrow back (ADelta -1, zip 421) one step down, and
      from the bottom round to the top. AIndex is MENU_SIZE or
      MENU_SPEED. }
    procedure TouchMenuStep(AIndex, ADelta: Integer);
    { An icon button (Sprite3D's way: a TPath in a TButton). }
    function AddIconButton(const AIcon, AHint: string; AOnClick: TNotifyEvent): TButton;
    { A text button. }
    function AddTextButton(const AText, AHint: string; AOnClick: TNotifyEvent): TButton;
    { An icon takes the colour the style gives the button's text. }
    procedure IconButtonApplyStyle(Sender: TObject);
    { Shows AIcon on button AButton. }
    procedure SetIcon(AButton: TButton; const AIcon: string);
    { Makes the sound player (FSoundNote says what is missing). }
    procedure StartSound;
    { Makes the chapter list (FChapterWord / Toc / Doc). }
    procedure BuildChapters;
    { The chapter list made the form's (FChapterWord / Toc / Doc / Title,
      FTocIsChapters, FChapterSource, the view's chapter breaks).
      @param(AList  the list (MakeChapters)) }
    procedure ApplyChapters(const AList: TChapterList);
    { The chapter word AWord is in, -1 before the first. }
    function ChapterOfWord(AWord: Integer): Integer;
    { Shows chapter AChapter and moves the audio to its first clip. }
    procedure GoChapter(AChapter: Integer);
    { The word being read or shown: the clip's first word, else the shown
      document's first word; -1 without a book. }
    function CurrentWord: Integer;
    { The first clip with words at or after word AWord, -1 when none. }
    function ClipFromWord(AWord: Integer): Integer;
    { Goes to clip AClip: played from there when playing, else highlighted
      and Play starts there. }
    procedure GoClip(AClip: Integer);
    { The block (paragraph) of word AWord in its document's layout. }
    function WordBlock(AWord: Integer): Integer;
    { What Previous / Next step by (UNIT_PHRASE, UNIT_SENTENCE,
      UNIT_PARAGRAPH): cbStep's choice, whose list starts with Phrase only
      in Learn to read. }
    function StepUnit: Integer;
    { Fills cbStep for the mode (Learn to read: Word, Sentence, Paragraph,
      Word chosen; else Sentence, Paragraph), keeping the unit when it can. }
    procedure FillSteps;
    { A unit (word, sentence or paragraph, by StepUnit) starts at word
      AWord. }
    function IsUnitStart(AWord: Integer): Boolean;
    { A unit AUnit (UNIT_*) starts at word AWord. }
    function IsUnitStartOf(AWord, AUnit: Integer): Boolean;
    { The last word of the unit that starts at word AWord. }
    function UnitEnd(AWord: Integer): Integer;
    { Opens the audio file of clip AClip in the player (extracted from the
      book once); False when it cannot (FSoundNote says why). }
    function OpenClipAudio(AClip: Integer): Boolean;
    { Learn to read: shows words AFirst .. ALast and says them, then
      stops (no sound for words without clips). }
    procedure SayWords(AFirst, ALast: Integer);
    { Learn to read: Next (ADirection 1) / Previous (-1). }
    procedure LearnStep(ADirection: Integer);
    { Makes the menu bar. }
    procedure BuildMenu;
    { The OS menu bar shows the items' changes (nothing to do on Linux,
      where FMX draws the bar). }
    procedure RefreshMenu;
    { Fills File > Recently Opened from FRecent. }
    procedure BuildRecentMenu;
    { A Recently Opened item: opens its book (Tag = index in FRecent). }
    procedure miRecentItemClick(Sender: TObject);
    { Fills File > Go to Footnote with the open book's notes. }
    procedure BuildNotesMenu;
    { A Go to Footnote item: shows the note (Tag = index in FNoteWords). }
    procedure miNoteClick(Sender: TObject);
    { File > Recently Opened > Clear the list. }
    procedure miClearRecentClick(Sender: TObject);
    { Opens book AIndex of FRecent; one no longer there is taken off the
      list (with a message). }
    procedure OpenRecent(AIndex: Integer);
    { Makes the library (hidden). }
    procedure BuildLibrary;
    { Shows the library: the open book remembered, the books listed again
      (RefreshBooks), then drawn (DrawLibrary) - the cover chosen kept on
      its book. }
    procedure ShowLibrary;
    { The library's books brought up to date (zip 534 - the audit's group
      2, its first half: ShowLibrary's listing part, unchanged): doubles
      out, the books folders listed, a book in two places read from the
      one there now and the missing dropped (a phone / TV), the web
      library asked (a desktop), EpubBuilder's new books taken in, the
      details an order needs read. Draws nothing. }
    procedure RefreshBooks;
    { The library drawn from FRecent as it is (zip 534: ShowLibrary's
      drawing part, unchanged): a cover per book of the library shown,
      faint when it cannot be read now, "Downloaded" on the device's
      copies, the title and the empty library's words, the layout, the
      cover chosen put back.
      A library with books ALWAYS has a cover chosen (zip 689): the one
      chosen before; the first one in a library other than the one drawn
      last; the book just read when it is AFromBook.
      @param(AWasSel  the cover chosen before (-1: none))
      @param(AWasName  its book's file name ('' : none))
      @param(AFromBook  AWasName is the book just closed - chosen even in
        another library) }
    procedure DrawLibrary(AWasSel: Integer; const AWasName: string; AFromBook: Boolean = False);
    { The library drawn again from FRecent as it is - nothing listed anew
      (zip 535: a new order, a book that was not opened after all): the
      cover chosen kept, the details an order needs read. }
    procedure RedrawLibrary;
    { Hides it (the page shows again). }
    procedure HideLibrary;
    { The library is showing. }
    function LibraryShowing: Boolean;
    { Places the covers: columns from the library's width (a phone) or
      its shape (a desktop, LIB_COLS_BASE), rows that scroll, the first
      cover over 2 x 2 tiles. }
    procedure LayoutLibrary;
    { recLibrary was resized: LayoutLibrary. }
    procedure recLibraryResized(Sender: TObject);
    { The page under the library must not scroll. }
    procedure recLibraryMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
      var Handled: Boolean);
    { A cover was clicked: its book (the open one: back to it). }
    procedure CoverClick(Sender: TObject);
    { File > Library. }
    procedure miLibraryClick(Sender: TObject);
    { Opens book FLibraryOpen. }
    procedure tmLibraryTimer(Sender: TObject);
    { The staged open: OpenBook's thread has read the package of the book
      (AHeader, ours to keep or free) - its page is shown at once.
      ADoc and AWord: the place kept from last time (-1: the first
      document of the reading order, its top). }
    procedure PreviewReady(AHeader: TEpubBook; ADoc, AWord, ATicket: Integer);
    { The staged open's page goes (the real one is there, or there is
      none). }
    procedure HidePreview;
    { A touch build: the thread of OpenBook has read AFileName - ABook
      (with its text), or nil and why not in AError. ATicket is
      FOpenTicket as it was when the thread was started. AChapters: the
      chapters the thread made (a book read in full, zip 389), else not
      Made. }
    procedure OpenDone(const AFileName: string; ABook: TEpubBook; const AError: string; ATicket: Integer;
      const AClipFirst, AClipLast: TArray<Integer>; const AChapters: TChapterList);
    { Reads one book of FScanQueue into the library and shows it; after the
      last one the settings are saved. }
    procedure tmScanTimer(Sender: TObject);
    { One new book into the library: its title read from it, put after the
      book read last - or, with AHold, kept in FScanDone until the whole
      batch has been read (a touch build: the library changes once). }
    procedure AddScanned(const AFileName: string; AHold: Boolean = False);
    { A touch build (zip 394): the book AName of FScanQueue read in a thread
      - its title, its details, its cover's picture; ScanReadDone after.
      @param(AName  the book) }
    procedure ScanRead(const AName: string);
    { The book read by ScanRead: its cover made (here: FMX's bitmaps),
      kept for the batch; the next one, or the batch into the library.
      @param(R  its library entry)
      @param(ACover  its cover's picture (nil: none, or the cover is made
        already))
      @param(AError  why it could not be read ('' = it was))
      @param(AMs  how long the reading took) }
    procedure ScanReadDone(const R: TRecentBook; const ACover: TBytes; const AError: string; AMs: UInt64);
    { The books of the batch read: into the library, prepared after, saved,
      shown. }
    procedure ScanBatchDone;
    { Takes a book that is in the library more than once out of it but for
      its first entry (zip 325 put books in two and three times). }
    procedure DropDoubleBooks;
    { Reads the details of the library's books that do not have them yet
      (their packages only; books from before zip 340), when the order
      needs them. }
    procedure EnsureLibraryMeta;
    { The library's books in the order shown (indexes into FRecent): the
      one read last first, the others by FLibrarySort. }
    function LibraryOrder: TArray<Integer>;
    { Puts the library in order ASort, keeps it, shows it again when it is
      on the screen. }
    procedure SetLibrarySort(ASort: TLibrarySort);
    { File > Library order > an order (Tag = TLibrarySort). }
    procedure miSortClick(Sender: TObject);
    { Highlights while reading aloud as AUnit says (ATrailing: only up to
      the word; AWord: the word over it in its own colour), keeps it,
      shows it on the word being read. }
    procedure SetHighlight(AUnit: THighlightUnit; ATrailing, AWord: Boolean);
    { Menu > Play in the background: kept and saved (a phone / tablet / TV;
      zip 463).
      @param(AOn  the book plays on when the app is left) }
    procedure SetPlayBackground(AOn: Boolean);
    { View > Highlight > Word / Phrase / Sentence (Tag = THighlightUnit). }
    procedure miHighClick(Sender: TObject);
    { View > Highlight > Trailing. }
    procedure miHighTrailingClick(Sender: TObject);
    { View > Highlight > Word in its own colour. }
    procedure miHighWordClick(Sender: TObject);
    { The desktop's View > Highlight items checked (and the two under the
      line enabled) as the settings say. }
    procedure CheckHighlightMenu;
    { The pad menu's Highlight row stepped ADelta (Word, Phrase,
      Sentence, round). }
    procedure StepHighlight(ADelta: Integer);
    { Highlights the words AFirst..ALast being read (a clip) as FHighUnit,
      FHighTrailing and FHighWord say. }
    procedure ShowReadHighlight(AFirst, ALast: Integer);
    { Cover AIndex (of FRecent) was clicked or tapped: back to the open
      book when it is that one, else it is opened. }
    procedure CoverChosen(AIndex: Integer);
    { The finger down in the touch library. }
    procedure LibScrollMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    { The finger up in the touch library: a tap on a cover chooses it. }
    procedure LibScrollMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    { Shows AText at the library's foot ('' = hides the line). }
    procedure LibraryNote(const AText: string);
    { File > Exit. }
    procedure miExitClick(Sender: TObject);
    { Makes the find bar (hidden). }
    procedure BuildFindBar;
    { Edit > Find: shows the find bar, the text selected. }
    procedure miFindClick(Sender: TObject);
    { Edit > Find next. }
    procedure miFindNextClick(Sender: TObject);
    { Edit > Find previous. }
    procedure miFindPreviousClick(Sender: TObject);
    { The find bar's close button / Esc. }
    procedure btnFindCloseClick(Sender: TObject);
    { Keys in the find box: Enter next, Shift+Enter previous, Esc close. }
    procedure edFindKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
    { Lists every match of AQuery in FFindHits (whole words, the last one
      may be the start of a word; case and punctuation ignored). }
    procedure FindAll(const AQuery: string);
    { Shows the next (ADirection 1) or previous (-1) match, from the place
      being read; round the book at its end. }
    procedure FindStep(ADirection: Integer);
    { The word the reader is at (the unit said in Learn to read, else the
      clip highlighted, else the shown document's first word); -1 = none. }
    function ReadingWord: Integer;
    { Puts the open book first in FRecent with its reading position. }
    procedure RememberBook;
    { Index in FRecent of the book with file name AFileName (the name
      without folder decides, for now: owner), -1 when none. }
    function RecentIndex(const AFileName: string): Integer;
    { EpubBuilder's output folder (Transcribed) looked through: a book there
      that is not in the library (FRecent) goes into it after the book read
      last, the newest first (owner, 2026-11-22: a benchmark's books kept,
      then "Reader had no content"). Called by ShowLibrary.
      @returns(how many were added) }
    function ScanTranscribed: Integer;
    { Goes to word AWord as when reading paused there: its clip
      highlighted, Play starts there. }
    procedure RestoreWord(AWord: Integer);
    { The shown document's block count, for the debug log.
      @returns(0 when no document is laid out) }
    function LayoutBlocks: Integer;
    { Reads dark mode, text size, speed and the recent books
      (SettingsFile). }
    procedure LoadSettings;
    { Writes them. }
    procedure SaveSettings;
    { The form's settings as uReaderSettings keeps them (zip 420): what
      SaveSettings writes, and what LoadSettings reads over. }
    function CurrentSettings: TReaderSettings;
    { The start of the sentence / paragraph that word AWord is in. }
    function UnitStart(AWord: Integer): Integer;
    { The start of the unit AUnit (UNIT_*) that word AWord is in. }
    function UnitStartOf(AWord, AUnit: Integer): Integer;
    { The last word of the unit AUnit that starts at word AWord. }
    function UnitEndOf(AWord, AUnit: Integer): Integer;
    { Selects in lbToc the chapter of word AWord (no jump). }
    procedure SyncToc(AWord: Integer);
    { Colours of the page and the panels for FDark. }
    procedure ApplyTheme;
    { lbToc's style is (re)applied: its background for FDark. }
    procedure TocApplyStyle(Sender: TObject);
    { The link panel's Done: the link ends, the panel closes, the library
      (a TV, an iPhone / iPad: with BookManager's books) or the offer of
      books when there are none. Zip 432 (it was the Done row's code).
      @param(AWhy  what the log says ended it) }
    procedure LinkDone(const AWhy: string);
    { tmLinkClose: a TV, an iPhone / iPad paired - its books are streamed,
      the link has nothing more to do, so the panel closes by itself (owner
      2026-11-28 13:39: Done was a tap for nothing). Not when the link
      ended meanwhile (Done, Cancel, BookManager's goodbye). }
    procedure LinkAutoClose(Sender: TObject);
    {$IFDEF IOS}
    { A button of the lock screen / Control Centre / headphones (iOS; zip
      439): play, pause, play / pause, the next sentence, the one before,
      a place on the bar - as the reader's own buttons do. }
    procedure NowPlayingCommand(ACommand: TNowPlayingCommand; ASeconds: Double);
    {$ENDIF}
    { The lock screen told what is read aloud (iOS): the book's title and
      author, the audio's length, the place and the rate - only when it
      changed (play / pause, another file, the place more than 2 s from
      where iOS has moved it on to). Called from UpdateControls and the
      play timer. }
    procedure UpdateNowPlaying;
    { A book BookManager offered was taken into the books folder (AFile;
      zip 442): the library shows it now (it is read from here from now on -
      the device's own copy first, zip 399); with a book open, the next
      time it shows. }
    procedure StreamOfferArrived(const AFile: string);
    { The streamed book of the same file name as the book ABook, from the
      BookManagers' lists ('' = none listed). }
    function StreamTwinOf(const ABook: string): string;
    { The copy of the book ABook on this device that may be removed (zip
      444): a streamed book's copy kept in the cache, or a book in this
      reader's own Books folder (an iPhone / iPad: anywhere in its
      Documents) - the only copy too, BookManager away or not (owner
      2026-11-28 16:02: "if I'm on a desert island there's no way to remove
      a book I've read 100 times already"; zip 453). '' and AWhy when there
      is none: 'not kept here', 'read where it is'. A book of a folder the
      user chose is never removed. }
    function DeviceCopyFile(const ABook: string; out AWhy: string): string;
    { Asks: remove the open book's copy on this device? Remove / Keep. }
    procedure AskRemoveCopy;
    { Removes it: the book closed (its place kept), the file deleted, the
      library shown - the book read from BookManager again. }
    procedure RemoveDeviceCopy;
    { The touch library: the cover at AIndex (FCoverImages) selected - the
      frame round it, prepared first in the background, the book the
      menu's book rows act on (zip 445). A menu box showing or just
      closed: nothing. }
    procedure SelectCover(AIndex: Integer);
    { The book the menu's book rows act on (zip 445): in the library the
      selected cover's, else the open book's ('' = none). The library's
      entry's name. }
    function MenuBook: string;
    { The MENU_ ids of the main menu's rows here: on the page every row
      (those that mean nothing faded); in the library only what can be
      done there - with a book selected, Open book, Remove the copy on
      this device (when there is one) and its cover first (owner
      2026-11-28 15:21; zip 447).
      @returns(the ids, in order) }
    function MainMenuIds: TArray<Integer>;
    { The MENU_ id of the main menu's row ARow (FMainRows).
      @param(ARow  the row)
      @returns(the id; -1 = none, or not the main menu) }
    function MainRowId(ARow: Integer): Integer;
    { The main menu's row of AId selected, when it is shown.
      @param(AId  MENU_...) }
    procedure SelectMain(AId: Integer);
    { The main menu's row of AId shows its value again, when it is shown.
      @param(AId  MENU_...) }
    procedure SetMainValue(AId: Integer);
    { MenuBook's title, for the menu's title (the file's name when it has
      none; shortened).
      @returns(the title; '' = no book) }
    function MenuBookTitle: string;
    { Cover AIndex (of FRecent) opened - CoverChosen's work without its
      check for a tap meant for the menu (the menu's Open book).
      @param(AIndex  of FRecent) }
    procedure OpenCover(AIndex: Integer);
    { The streamed book that is the same as the device's book ABook: in a
      BookManager's list now (StreamTwinOf), else the one its entry was
      read as before (TRecentBook.Stream; zip 453).
      @param(ABook  the library's entry's name)
      @returns(its address; '' = none known) }
    function TwinFor(const ABook: string): string;
    { A paired BookManager's list is not known now (not heard since the
      start): a book not found in the lists may still be one of its.
      @returns(the answer) }
    function StreamListsUnknown: Boolean;
    { The library shown (zip 471): the one chosen in Select Library, else
      BookManager when this reader is paired with one, else Public (a new
      install - and App Review - sees Public's books at once). Not an
      iPhone / iPad or Android (zip 480): BookManager.
      @returns(LIBRARY_BOOKMANAGER, a web library's id or
        LIBRARY_DOWNLOADED) }
    function ShownLibrary: string;
    { A library's name: "BookManager", "Public", "Downloaded".
      @param(AId  its id)
      @returns(the name) }
    function LibraryName(const AId: string): string;
    { The book AName is left out of the library now: a streamed book of a
      library that is not the one shown; since zip 483 (an iPhone / iPad,
      Android) a book read from a file here while Downloaded is not the
      one shown - the device's own books are in Downloaded (owner
      2026-11-30 05:13; before, they were shown in every library), and
      since zip 561 in the library shown when it lists the same book.
      @param(AName  the library's entry's name)
      @returns(the answer) }
    function LibraryHides(const AName: string): Boolean;
    { The library's books shown now (FRecent without those LibraryHides).
      @returns(how many) }
    function ShownBookCount: Integer;
    { A paired BookManager's books can be read now (one in the library's
      books folders is on the network and has answered).
      @returns(the answer) }
    function BookManagerUp: Boolean;
    { The web library shown (if it is one) is a books folder of the library,
      and is asked for its list when it has not given it this run - at once
      with AForce, else every WEB_LOOK_MS (the stream timer's look).
      @param(AForce  asked now, not waiting for the minute) }
    procedure WebLook(AForce: Boolean);
    { Select Library (iPhone / iPad; zip 471 - it replaces Get books from
      BookManager): BookManager, the web libraries, Back. }
    procedure ShowLibraryChooser;
    { A row of Select Library chosen.
      @param(AIndex  the row) }
    procedure LibraryChosen(AIndex: Integer);
    { Select Library's Back: the menu it was opened from. }
    procedure LibraryChooserBack;
    { Download book may be offered for ABook (zip 474): a streamed book
      its list lets be kept on a device ("downloadable"), its size known,
      readable now, not being downloaded.
      @param(ABook  the library's entry's name)
      @returns(the answer) }
    function MayDownload(const ABook: string): Boolean;
    { AFile is a copy Download book wrote (FDownloads; zip 648).
      @param(AFile  a path)
      @returns(the answer) }
    function DownloadedHere(const AFile: string): Boolean;
    { Download book (zip 474): the room checked first - refused with a note
      when it would leave less than 1 GB free - then the book fetched into
      the Books folder in the background (a note says so); the library
      reads it from there once it is in.
      @param(ABook  the library's entry's name) }
    procedure DownloadBook(const ABook: string);
    { A download is over (the window's thread): the library shows the book
      from its file; why not, in a note when no menu is showing.
      @param(ATitle  the book's title)
      @param(AFile  its file ('' = not downloaded))
      @param(AWhy  why not) }
    procedure BookDownloaded(const ATitle, AFile, AWhy: string);
    { A library cover marked as a book downloaded to this device (zip 475,
      owner 2026-11-29 19:32: "add a small marker to the top-left of the
      book saying "Downloaded". As the book cover may be any colour make
      sure it's visible with a 2 colour border"): a small dark label at the
      top-left with a white border inside a black one. Since zip 586 the
      same label says "Cached" on a streamed book kept whole in the cache.
      @param(AImg  the cover)
      @param(AWord  the label's word) }
    procedure MarkDownloaded(AImg: TImage; const AWord: string = 'Downloaded');
    { A cover of the touch library held (zip 476): the book selected and
      the library's menu opened for it (its rows first - Open book,
      Download book, Remove the copy ...).
      @param(AIndex  the cover (of FCoverImages)) }
    procedure CoverMenu(AIndex: Integer);
    { tmLinkClose started (made the first time): the link panel closes by
      itself in 1.5 s (LinkAutoClose; zip 432, shared by zip 477). }
    procedure StartLinkAutoClose;
    { A paired BookManager is on the network and has answered while the
      link panel waits for one (FLinkAwaitsManager; owner 2026-11-29 19:48:
      "Switching from Public to Bookmanager with bookmanager closed
      triggered a link session. BookManager automatically connected after
      a while but the link dialog stayed open. It should automatically
      close when a link is established"): the panel says so and closes by
      itself, as after a pairing. Zip 477. }
    procedure LinkCloseWhenUp;
    { File > Select library (a desktop's menu bar; zip 484). }
    procedure miSelectLibraryClick(Sender: TObject);
    { The books a library lists now (FFolderBooks), shown or not - more
      than none while its view is empty = they are all this device's own,
      in Downloaded (one entry per file name, the device's copy first; zip
      488's desktop text, zip 490's empty box on a phone, a tablet or a TV).
      @param(ALibrary  the library's id - LIBRARY_BOOKMANAGER or a web one)
      @returns(how many) }
    function LibraryListedCount(const ALibrary: string): Integer;
    { Book AName is in a books folder that could not be read this time
      (FAwayTrees - its card or drive taken out; zip 492).
      @param(AName  the library's entry's name)
      @returns(the answer) }
    function BookOnAwayVolume(const AName: string): Boolean;
    { A TV remote's Up / Down on the page (zip 498; zip 500 a paragraph at
      a time, as the Apple TV's block): Down the next paragraph, Up the
      one before - from its first sentence; playing, the sound from there,
      paused, it is lit and Play starts there. Before zip 498 the page
      moved and the reading pulled it straight back. AStep 0 (Left / Right
      with nothing lit): the sentence in the middle of the page.
      @param(AStep  -1 up, 1 down, 0 none) }
    procedure TvMoveText(AStep: Integer);
    { This reader's own Books folders (zip 501): FBooksFolder, and on
      Android the same EpubUnum/Books in the app's folder on every other
      volume mounted now (a memory card, a USB drive - Android lists them,
      getExternalFilesDirs) - what the library reads as its own, labels
      "Downloaded" and may remove, and where Download book may write.
      @returns(the folders, the built-in one first) }
    function OwnBooksFolders: TArray<string>;
    { Book file AName is on a memory card or USB drive that is not there
      now (Android: /storage/<volume>/ missing - zip 501): kept in the
      library, faint, not taken for gone.
      @param(AName  the library's entry's name)
      @returns(the answer) }
    function OnMissingVolume(const AName: string): Boolean;
    { Downloads streamed book ABook into AFolder (Download book's work
      until zip 501, its folder then always FBooksFolder): the room
      checked first, the note "Downloading", the cache's copy dropped
      when it is in (zip 497).
      @param(ABook  the streamed book)
      @param(AFolder  the Books folder to write to) }
    procedure DownloadBookTo(const ABook, AFolder: string);
    { A Download to row's name: "This TV" for the built-in folder, else
      "Drive <volume>".
      @param(AFolder  the Books folder)
      @returns(the name) }
    function DownloadPlaceName(const AFolder: string): string;
    { Download to's row AIndex chosen (zip 501): kept as the next time's
      answer, the book downloaded there.
      @param(AIndex  the row) }
    procedure DownloadToChosen(AIndex: Integer);
    { Book file AName is in one of the folders AFolders (or in one of
      their folders) - the reader's own Books folders (zip 501).
      @param(AName  a book's path)
      @param(AFolders  the folders)
      @returns(the answer) }
    function InOwnFolder(const AName: string; const AFolders: TArray<string>): Boolean;
    { A TV: remote key AKey was a press - the remote's picture with its
      button lit, and what it did, for REMOTE_PRESS_MS (zip 507); keys
      with no picture: nothing.
      @param(AKey  the key) }
    procedure RemotePressed(AKey: Word);
    { Shows the remote's picture of button AName (art/remotes' names:
      up, ok, back ...) with ACaption under it in the window's bottom
      right corner, hidden again after REMOTE_PRESS_MS.
      @param(AName  the button)
      @param(ACaption  the words under it) }
    procedure ShowRemotePress(const AName, ACaption: string);
    { FRemoteTimer: the press picture's time is up. }
    procedure RemoteTimerTimer(Sender: TObject);
    { A TV's Controls (zip 509, owner 2026-11-30 13:19: "try both"): the
      Remote page - "Picture at each press" On / Off (the first row since
      zip 510), each button of the remote and what it does, Back; the
      remote's picture on the left of the rows (the menu leaves it room
      since zip 510) with the selected row's button lit. }
    procedure ShowRemoteHelp;
    { The Remote page's picture: the selected row's button. }
    procedure RemoteHelpFollow;
    { The Remote page left: its picture hidden. }
    procedure RemoteHelpEnd;
    { The Remote page's "Picture at each press" changed (kept). }
    procedure ToggleRemotePresses;
    { The keyboard and mouse's Controls page shown (zip 621): the drawn
      keyboard and mouse on the left of its rows, the selected row's keys
      lit; it follows the row (FKeysTimer) and goes when the page does. }
    procedure ShowKeysHelp;
    { The keyboard page's picture: laid out for the window and lit for
      the selected row. }
    procedure KeysHelpFollow;
    { The keyboard page left: its picture hidden. }
    procedure KeysHelpEnd;
    { FKeysTimer: the row selected, the window's size and the page itself
      looked at. }
    procedure KeysTimerTimer(Sender: TObject);
    { The folder of the pads' pictures: "pads" beside the program (on the
      Mac the bundle's Contents/Resources/pads), else - a build run from
      the repository - its art/pads/render (zip 622).
      @returns('' when there is none) }
    function PadPicFolder: string;
    { The pad's picture AName of model AModel, if there is one.
      @param(AModel  'xbox', 'ps5', 'steam')
      @param(AName  a button's picture ('a', 'up' ...) or 'idle')
      @returns(the file; '' when it is not there) }
    function PadPicFile(const AModel, AName: string): string;
    { The pad's Controls page shown with its picture (zip 622) - the rows'
      pictures given; it follows the row (FPadPicTimer) and goes when the
      page does. }
    procedure ShowPadPicHelp;
    { The pad page's picture: the selected row's button (two in turn),
      laid out for the window. }
    procedure PadPicFollow;
    { The pad page left: its picture hidden. }
    procedure PadPicEnd;
    { FPadPicTimer: the row selected, the turn of a row of two, the window's
      size and the page itself looked at. }
    procedure PadPicTimerTimer(Sender: TObject);
    { The Controls page's box and picture (zip 628 - the picture above the
      rows, the owner 23:59: "This will need laying out differently owing
      to image aspect ratio"): the next Show's width and picture room set
      for a picture AAspect wide to 1 high; the height it will have.
      @param(AAspect  the picture's width over its height)
      @returns(the picture's room, px) }
    function ControlsPicRoom(AAspect: Single): Single;
    { The Controls page made again, on the same row, when the pad in hand
      is not the one it was made for (zip 633 - the owner swaps pads to
      see each one's page). }
    procedure ControlsFollowPad;
    { Book ABook (ATitle) is being downloaded to place APlace: in the
      downloads' bar until it is in (zip 512).
      @param(ABook  the streamed book)
      @param(ATitle  its title)
      @param(APlace  where it goes, as Download to names it) }
    procedure DownloadWatch(const ABook, ATitle, APlace: string);
    { Book ABook's download ended (in or not): out of the bar.
      @param(ABook  the book) }
    procedure DownloadUnwatch(const ABook: string);
    { FDownTimer: the bar brought up to date (hidden when nothing is
      being downloaded). }
    procedure DownTimerTimer(Sender: TObject);
    { The download dialog's Cancel: the download stopped, its .part gone
      (zip 514); the dialog and its line in the bar go at once, not when
      the fetching has stopped (zip 515). }
    procedure DownFrameCancel(Sender: TObject);
    { The download's dialog put away (the download goes on in the bar at
      the foot when it has not ended) - Back, or its download ended (zip
      536: one place where two did it).
      @param(AWhy  logged when not '' ) }
    procedure DownDialogHide(const AWhy: string);
    { The page, contents and title cleared after an open that failed (zip
      518: EpubUnum1OpenFailed's first half). }
    procedure OpenFailedClear;
    { Says why book AFileName was not opened: a note on a phone / TV (zip
      518, owner 2026-11-30 17:05: Android's raw "java.io.
      FileNotFoundException: open failed: ENOENT" in a system box - "this
      super-friendly message"), the message box on a desktop.
      @param(AFileName  the book ('' = not known))
      @param(AMessage  what went wrong) }
    procedure OpenFailedSay(const AFileName, AMessage: string);
    { Opening book AFileName failed with AMessage (the page cleared by the
      caller - OpenFailedClear - when an open failed; not when OpenRecent
      finds the book gone, zip 523): when its file is gone
      (deleted or moved outside the reader) it is taken off the library and
      said so in words; otherwise why, in a note. The library is shown.
      @param(AFileName  the book)
      @param(AMessage  what went wrong) }
    procedure BookOpenFailed(const AFileName, AMessage: string);
    { The title of the empty library's box for library AShown (zip 520,
      owner 17:39: "why do they not share a subroutine?"; words cut to the
      title in zip 524 - the box is Select library's rows): Downloaded with
      nothing in it; a library whose books are all here already (zip 490);
      BookManager not heard, or with no books; a web library that has not
      answered. Logged.
      @param(AShown  the library shown)
      @returns(the title) }
    function EmptyLibraryTitle(const AShown: string): string;
    { Tells the user something (zip 523 - the audit's group 3): the
      reader's own note wherever the menus are the pad's / touch ones (a
      phone, tablet, TV, Big Picture), the system's box on a desktop - one
      place to choose, never Android's box on a TV (the cover chooser's
      four, 17:05's ENOENT).
      @param(ATitle  the note's title (the box shows the text alone))
      @param(AText  what is said) }
    procedure Say(const ATitle, AText: string);
    { The books in Downloaded: the device's own (not streamed), there or
      on a card taken out (zip 524).
      @returns(how many) }
    function DownloadedCount: Integer;
    { Select library's rows (zip 524 - the chooser's and the empty
      library's box are one list): BookManager, the web libraries,
      Downloaded (faded when it has no books - owner 18:29: "it should be
      disabled if there are no downloads"), Choose a books folder
      (Android, zip 525), Back when ABack.
      @param(AShown  the library shown now: its row chosen first, unless
        faded - then BookManager)
      @param(ABack  with a Back row)
      @param(ASel  the row to choose first)
      @returns(the rows) }
    function LibraryRows(const AShown: string; ABack: Boolean; out ASel: Integer): TArray<TPadMenuItem>;
    { Whether library book AName can be read now (zip 526: was
      BookThere, BookAvailable and the tests beside them), from the last
      listing - nothing asked of Android here. Gone: a path whose file is
      not there (and not on a card or drive taken out); a books folder's
      address its folder's last listing has not (a query of each document,
      zip 346, took the book just found for gone - the library emptied
      itself as fast as it filled); not known (not listed yet, its folder
      not read this time - zip 517, a web library not shown - zip 471) is
      not gone. Away: BookOnAwayVolume. Unreachable: a streamed book whose
      BookManager or web library is not answering. Else here.
      @param(AName  the library's entry's name)
      @returns(the state) }
    function BookState(const AName: string): TBookState;
    { Says why book AName cannot be read now (zip 526: OpenRecent's three
      notes, worded in one place): away - its folder, card or drive is not
      there; unreachable - its web library has not answered (asked again
      now) or its BookManager is not on the network. Gone is
      BookOpenFailed's.
      @param(AName  the library's entry's name)
      @param(AState  bsAway or bsUnreachable) }
    procedure SayNotReadable(const AName: string; AState: TBookState);
    { View > Differences...: the window of the book's places where its
      text and narration disagree (EpubBuilder's - TEpubBook.Differences),
      chapter, location, length and words; a double-click goes there
      (GoDifference). Desktop only, for now (owner, 2026-12-01: "to get
      an idea of functionality and will become a proper UI item later"). }
    procedure miDifferencesClick(Sender: TObject);
    { Goes to place AIndex of the book's Differences: narration not in
      the text - the clip of the text read before it (playing on from
      there when playing); text not read - its first word, shown, nothing
      playing (Play starts there). }
    procedure GoDifference(AIndex: Integer);
    { Makes the library's bar (a desktop; zip 562). }
    procedure BuildLibraryBar;
    { The library's bar: its order chosen. }
    procedure cbLibSortChange(Sender: TObject);
    { LIB_LOOK_MS after the start: an empty library is worded again. }
    procedure tmLibLookTimer(Sender: TObject);
    { A spinner over a cover: at a start, a book that may yet be found -
      its BookManager not heard so far, or its file gone while a paired
      BookManager may list it. Not "Unavailable" before that is sure
      (zip 569, the owner: "show a spinner while unsure of a book's
      status at startup").
      @param(AImg  the cover) }
    procedure MarkChecking(AImg: TImage);
    { The mouse was used (not a touch build's finger): the keyboard and
      mouse are the control method now (SetPadKeys; zip 578). }
    procedure PointerUsed;
    { The pad menu's OnPointer: a press on it by the mouse. }
    procedure PadMenuPointer(Sender: TObject);
    { The library leaves book AName out because it cannot be read now and
      FHideUnavailable says so (zip 583). Never the open book; never while
      the start's LIB_LOOK_MS has it under a spinner.
      @param(AName  the library's entry's name)
      @returns(the answer) }
    function UnavailableHidden(const AName: string): Boolean;
    { What makes two library entries one book across EDITIONS (zip 643):
      the title without its subtitle and the author's key (AuthorKeyOf),
      in lower case; '' (never merged) without a title or an author.
      @param(R  the library's entry)
      @returns(the key) }
    function EditionKey(const R: TRecentBook): string;
    { Entry AI is the better copy of a book than entry AJ (zip 643): the
      open book first, then one that can be read now, then one on this
      device (its own file, or a whole copy cached), then the one read
      last.
      @param(AI  an index into FRecent)
      @param(AJ  another)
      @returns(the answer) }
    function EditionBetter(AI, AJ: Integer): Boolean;
    { For each entry of FRecent, whether the library shows it (zip 643 -
      the owner: "It's also got duplicates"): of the entries of one book
      in other editions (EditionKey - two BookManagers each with its own
      file of it) only the best (EditionBetter); the others keep their
      places and are left out (and are in no count - zip 646). Entries of
      another library are True (DrawLibrary leaves them out itself).
      @param(AOrder  the library's order (LibraryOrder))
      @returns(by FRecent's index) }
    function EditionsShown(const AOrder: TArray<Integer>): TArray<Boolean>;
    { The time is shown (zip 647 - the owner: "As we've got a load of
      space at the top lets add the current time HH:MM:SS"): Big Picture
      and a TV - a phone, a tablet and a desktop window have the system's
      own clock in sight.
      @returns(the answer) }
    function ClockShown: Boolean;
    { tmClock: the time (HH:MM:SS) at the library's top and at the page's
      foot's right; the open book's title and author at the foot's left. }
    procedure tmClockTimer(Sender: TObject);
    { The books in Cached: the streamed ones with a whole copy kept here
      (StreamHasCopy; zip 585).
      @returns(how many) }
    function CachedCount: Integer;
    { Row AId opens a submenu (uReaderMenu's READER_MENU_SUB; zip 587).
      @param(AId  MENU_...)
      @returns(the answer) }
    function IsSubMenu(AId: Integer): Boolean;
    { From a submenu to the menu it was opened from, on its row. }
    procedure SubMenuBack;
    { Settings' Columns stepped: Auto, LIB_COLS_MIN .. LIB_COLS_MAX and
      round again; the library laid out anew, the setting kept (zip 595).
      @param(ADelta  +1 / -1) }
    procedure StepLibColumns(ADelta: Integer);
    { Settings' Font stepped: Default, then ReaderFonts' and round again;
      the page laid out anew in it, the setting kept (zip 598).
      @param(ADelta  +1 / -1) }
    procedure StepReadFont(ADelta: Integer);
    { FormKeyDown's work (zip 603: FormKeyDown itself sees to it that the
      Mac's Esc is never passed on in Big Picture).
      @param(Sender  the form)
      @param(Key  the virtual key; 0 when taken)
      @param(KeyChar  its character; #0 when taken)
      @param(Shift  the modifier keys) }
    procedure KeyDownDo(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
    { The pad menu's OnGesture (zip 607): the mouse's right button is the
      pad's B - in a submenu the menu it was opened from, in a row's page
      the menu, in the menu itself closed; its wheel moves the row chosen.
      @param(Sender  the menu)
      @param(AGesture  PADMENU_RIGHT_CLICK, PADMENU_WHEEL_UP or PADMENU_WHEEL_DOWN) }
    procedure PadMenuGesture(Sender: TObject; const AGesture: string);
    { The clip the open book's NARRATION starts at - "the start of the
      book" as the reader means it, its first spoken word (zip 568's rule,
      a function since zip 607): the last place in the first clips where
      the audio goes back by more than a minute (the clips before it are
      a title page's, timed at the audio's end); 0 when there is none.
      @returns(the clip; -1 with no book or no sound) }
    function NarrationStartClip: Integer;
    { The page's OnMouseWheel (zip 609; the owner: "The scroll wheel
      still scrolls thru book. Stop this UNLESS the player is paused"):
      while the book is being read aloud the wheel is taken and does
      nothing - the page follows the reading; paused (or a book with no
      sound) the view scrolls as before. Not a touch build's.
      @param(Sender  the view)
      @param(Shift  the modifier keys)
      @param(WheelDelta  how far)
      @param(Handled  True: the view does not scroll) }
    procedure View1MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; var Handled: Boolean);
    { A book with no sound, stepped as one with sound is while paused
      (zip 610; the owner: "the while paused actions should do what the
      other bindings do but leave the pause state alone. This also allows
      the reading of ePub with no audio ... as they will always be
      treated as Paused"): the sentence at the new place lit and brought
      into view. Nothing lit yet: the sentence in the middle of the page.
      @param(AUnit  UNIT_PARAGRAPH or UNIT_SENTENCE)
      @param(AStep  -1 the one before (first this one's start), +1 the next) }
    procedure TextMove(AUnit, AStep: Integer);
    { A desktop build's library: the left button (a finger on the Steam
      Deck's screen, which comes as the mouse) pressed on a cover or the
      box under the covers - a drag may begin (zip 665; the owner
      2026-12-05: "touch devices Library responded to swipe-up/down by
      scrolling the library"). A touch build's box has its own finger.
      @param(Sender  the cover or the scroll box)
      @param(Button  which button)
      @param(Shift  the modifier keys)
      @param(X  where, in Sender's units)
      @param(Y  where, in Sender's units) }
    procedure LibDragDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    { The pointer moved with the button down: past TAP_SLOP up or down it
      is a drag, and the covers follow it.
      @param(Sender  the control that has the mouse)
      @param(Shift  the modifier keys)
      @param(X  where, in Sender's units)
      @param(Y  where, in Sender's units) }
    procedure LibDragMove(Sender: TObject; Shift: TShiftState; X, Y: Single);
    { The button let go: the drag ends (a cover's click after a drag
      opens nothing - CoverClick reads FLibDragged).
      @param(Sender  the control that has the mouse)
      @param(Button  which button)
      @param(Shift  the modifier keys)
      @param(X  where, in Sender's units)
      @param(Y  where, in Sender's units) }
    procedure LibDragUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
    { Settings > Storage (zip 669; the owner 2026-12-05 12:40: "Add the
      storage menu to settings"): a row per place that is ON, in the order
      of use - what it holds and its free space - then Other drives (the
      found ones that are off - zip 676), Book indexes (the store's size,
      the old "Book storage" row) and Back. The drives found are merged
      into FStorePlaces first.
      @param(ASel  what to select: a place's index, or STORE_ROW_*) }
    procedure ShowStoragePage(ASel: Integer);
    { Storage's Other drives (zip 676; the owner 13:49 of a computer's
      drives all on the page: "OK, loads of places to store on my laptop
      of course" - and "OK" to this): the places found that are OFF, each
      opening its page (Use this place turns it on: then it is on the
      Storage page, last in the order), Back.
      @param(ASelPlace  the place to select (its index), else the first) }
    procedure ShowStoreOthers(ASelPlace: Integer);
    { A row of Other drives chosen.
      @param(AIndex  the row) }
    procedure StoreOthersChosen(AIndex: Integer);
    { Back from a place's page: Storage (a place on) or Other drives (one
      off), on its row (zip 676). }
    procedure StorePlaceBack;
    { A place's own page: Use this place, Downloads up to, Cache up to,
      Move up / down, Clear the cache here, Back; its use at the foot.
      @param(AIndex  the place in FStorePlaces)
      @param(ASelKind  the PLACE_ROW_ to select, when it is shown) }
    procedure ShowStorePlace(AIndex, ASelKind: Integer);
    { A row of the Storage page chosen.
      @param(AIndex  the row) }
    procedure StorageChosen(AIndex: Integer);
    { A row of a place's page chosen.
      @param(AIndex  the row) }
    procedure StorePlaceChosen(AIndex: Integer);
    { Left / right on a place's page: its on / off or a limit stepped.
      @param(ADelta  -1 or +1) }
    procedure StorePlaceStep(ADelta: Integer);
    { A place as the pages name it: "This Steam Deck", "This computer",
      "Drive E:", a drive's or folder's own name.
      @param(AIndex  the place in FStorePlaces)
      @returns(the name) }
    function StorePlaceName(AIndex: Integer): string;
    { What a place holds now: its downloaded books, its cached copies and
      its free space (this device's own: a desktop's books are the files
      Download book wrote; a phone's, its Books folder's).
      @param(AIndex  the place in FStorePlaces)
      @param(ABooks  the books' bytes)
      @param(ACache  the cached copies' bytes)
      @param(AFree  free bytes, -1 not known)
      @param(ANBooks  how many books)
      @param(ANCache  how many copies)
      @returns(@false when the place is not there now - all 0) }
    function StorePlaceUse(AIndex: Integer; out ABooks, ACache, AFree: Int64; out ANBooks, ANCache: Integer): Boolean;
    { Clear the cache here: every cached copy of the place deleted but the
      open book's (it is being read from it).
      @param(AIndex  the place in FStorePlaces) }
    procedure ClearStoreCache(AIndex: Integer);
    { Book indexes' value: the store's size and what it holds ("< 100 MB,
      25 MB used >"), as the old "Book storage" row said it.
      @returns(the words) }
    function StoreIndexesValue: string;
    { FStreams' OnKnown: a paired BookManager's last address changed - kept
      (zip 671).
      @param(AText  them all, id=host:port a line) }
    procedure StreamKnown(const AText: string);
    { Look on this network: how far it has come, into the link panel (zip
      673).
      @param(ADone  addresses asked)
      @param(ATotal  to ask)
      @param(AFound  "name at address" each BookManager found)
      @param(AFinished  the end) }
    procedure LinkScanned(ADone, ATotal: Integer; const AFound: TArray<string>; AFinished: Boolean);
    { The BookManagers the link panel lists (zip 675): those heard, then
      those paired and not heard - each once, by its id.
      @param(AIds  their ids, lower case)
      @param(ANames  their names as shown (nick, else name; "BookManager
        on " left off))
      @param(AHeard  heard now)
      @param(APaired  this reader holds a token for it)
      @param(AHosts  the address heard at ('' when not heard))
      @param(APorts  the port heard at (0 when not heard)) }
    procedure LinkManagers(out AIds, ANames: TArray<string>; out AHeard, APaired: TArray<Boolean>;
      out AHosts: TArray<string>; out APorts: TArray<Integer>);
    { A BookManager's state as its row says it: "paired - 27 books",
      "paired - not on the network", "not paired".
      @param(AId  its id)
      @param(AHeard  heard now)
      @param(APaired  paired)
      @returns(the words) }
    function LinkManagerState(const AId: string; AHeard, APaired: Boolean): string;
    { The link site's pairing (its code, or Looking for your BookManagers
      in an account), its Cancel going back to AFrom (zip 675: StartPairing's
      own part, also reached from an unpaired BookManager's box).
      @param(AFrom  MODE_MAIN, MODE_FOLDERS, MODE_START or MODE_LINK) }
    procedure StartSitePairing(AFrom: Integer);
    { The storage places as a download or an offer is put in them (zip
      677): FStorePlaces in their order, each with its folders and limit;
      this device's own downloads counted by FDownloads on a desktop (its
      Books folder holds EpubBuilder's books too).
      @returns(StoreChooseDownload's places) }
    function StoreTargets: TArray<TStoreTarget>;
    { The library shown has nothing to show (DrawLibrary): another is shown
      instead - Private when a paired BookManager is on the network and has
      answered, else Public (zip 680; ui-design 1, AN EMPTY LIBRARY). Not
      in the first LIB_LOOK_MS of a run, not while a paired BookManager's
      list is coming, not while a library chosen waits for a pairing; never
      away from Public (always there - its list may still be coming).
      @returns(another was chosen - shown at once after this drawing) }
    function EmptyLibraryMove: Boolean;
    { The downloaded book ABook's file, when it may be moved to another
      storage place (zip 685): not streamed, the reader's own copy
      (DeviceCopyFile), no move under way. The open book too (zip 686: it
      is closed before it is moved).
      @param(ABook  the book)
      @returns(its file; '' = not) }
    function MovableFile(const ABook: string): string;
    { The storage places a file of ASize bytes in AFolder may move to: on,
      with room for it, not where it is.
      @param(AFolder  where it is)
      @param(ASize  its bytes)
      @returns(the places, in the Storage order) }
    function MoveTargetsFor(const AFolder: string; ASize: Int64): TArray<TStoreTarget>;
    { This book > Move to...: the places with room for it, Back. }
    procedure ShowMoveTo;
    { A row of Move to... chosen: the book copied there.
      @param(AIndex  the row) }
    procedure MoveToChosen(AIndex: Integer);
    { The copy's progress (the window's thread).
      @param(ADone  bytes copied)
      @param(ATotal  the book's) }
    procedure MoveStep(ADone, ATotal: Int64);
    { The move ended (the window's thread): the library, the downloads list
      and the settings follow the file - or why not.
      @param(AFrom  the file it was)
      @param(ATo  the file it is ('' = not moved))
      @param(AWhy  why not) }
    procedure MoveDone(const AFrom, ATo, AWhy: string);
    { The move's box: Cancel (A / Enter, B / Esc too).
      @param(Sender  the box) }
    procedure MoveCancelClick(Sender: TObject);
    { The open book closed - its place kept by RememberBook first (zip 687:
      the library never has a book open behind it - the owner: "It should
      not be open when on the library screen"). Nothing when none is. }
    procedure CloseOpenBook;
    { MoveStep queued from the copy's thread with its own copies.
      @param(ADone  bytes copied)
      @param(ATotal  the book's) }
    procedure QueueMoveStep(ADone, ATotal: Int64);
    { MoveDone queued from the copy's thread with its own copies.
      @param(AFrom  the file it was)
      @param(ATo  the file it is ('' = not moved))
      @param(AWhy  why not) }
    procedure QueueMoveDone(const AFrom, ATo, AWhy: string);
    { The places told to uStreamBook for the offers (its thread): at each
      SaveSettings and when streaming starts (zip 677). }
    procedure PublishStoreTargets;
  end;

var
  { The main form. }
  frmMain: TfrmMain;

implementation

{$R *.fmx}

uses
  {$IFDEF MSWINDOWS}
  Winapi.Windows,
  {$ENDIF}
  {$IFDEF POSIX}
  // System.SysUtils.DeleteFile's inline body expands only with it (H2443)
  Posix.Unistd,
  // and RenameFile's (H2443, owner's build 2026-11-27)
  Posix.Stdio,
  {$ENDIF}
  // a TV: the remote's OK and Menu given FMX keys (TvKeyMappings)
  FMX.KeyMapping,
  System.UIConsts, System.Generics.Defaults,
  FmxWineCanvas, FmxSkiaCanvas, uSteam, uInhibit, uQuitSignal, uReaderInput, uReaderMenu, uMacWindow, uCards,
  // zip 416, uMain's first split: its plain routines, unchanged - the
  // reader's files and folders, the covers, "Open with", small helpers
  // (last: they win over a name in a unit above, as uMain's own did)
  uReaderFiles, uReaderCovers, uOpenWith, uReaderUtil;

const
  { Text size step, px. }
  SIZE_STEP = 2;
  { The background preparation waits this long (ms) after the library has
    read its books, after the program starts and after an open, before it
    starts a book (zip 390: what is opened right after never meets it). }
  PREP_QUIET_MS = 15000;
  { The smallest text on a Steam Deck (Steam's advice for its 7" screen:
    24 at the least - owner, 2026-11-18; the default 20 was too small). }
  SIZE_MIN_DECK = 24;
  { The pad's buttons, in the order of PAD_ACTIONS. }
  PAD_UP = 0;
  { Down. }
  PAD_DOWN = 1;
  { Left. }
  PAD_LEFT = 2;
  { Right. }
  PAD_RIGHT = 3;
  { Play / pause, choose (A). }
  PAD_PLAY = 4;
  { Back (B). }
  PAD_BACK = 5;
  { Say it again (X). }
  PAD_AGAIN = 6;
  { Dark mode (Y). }
  PAD_DARK = 7;
  { Previous sentence (left shoulder). }
  PAD_SENTENCE_PREV = 8;
  { Next sentence (right shoulder). }
  PAD_SENTENCE_NEXT = 9;
  { Previous chapter (left trigger). }
  PAD_CHAPTER_PREV = 10;
  { Next chapter (right trigger). }
  PAD_CHAPTER_NEXT = 11;
  { The menu (Start). }
  PAD_MENU = 12;
  { The library (Select / View). }
  PAD_LIBRARY = 13;
  { The action names, as in tools/gen_reader_input.py's manifest. }
  PAD_ACTIONS: array[0..13] of string = ('Up', 'Down', 'Left', 'Right', 'Play', 'Back', 'Again', 'Dark',
    'SentencePrev', 'SentenceNext', 'ChapterPrev', 'ChapterNext', 'Menu', 'Library');
  { (The menu's rows - MENU_RESUME .. MENU_LAST - their words and each
    menu's list are uReaderMenu's since zip 581: GENERATED from the
    tables of tools/gen_reader_menu.py. A row is added, moved or taken
    out THERE; what it does stays here, by its MENU_ number.) }
  { Who holds the copyright, for About - A PLACEHOLDER until the owner
    says (the repository names no holder; WhisperBooks is its GitHub
    organisation). }
  ABOUT_COPYRIGHT = 'Copyright (c) 2026 WhisperBooks. All rights reserved.';
  { The library's orders, as the menus name them. }
  LIBRARY_SORT_NAMES: array[TLibrarySort] of string = ('Recent', 'Title', 'Author', 'Year', 'Genre');
  { What is highlighted, as the menus name it. }
  HIGHLIGHT_NAMES: array[THighlightUnit] of string = ('Word', 'Phrase', 'Sentence');
  { Highlight type, as the menus name it (False = all of it). }
  HIGHLIGHT_TYPE_NAMES: array[Boolean] of string = ('All', 'Trailing');
  { FMenuMode: the main menu. }
  MODE_MAIN = 0;
  { The contents. }
  MODE_CONTENTS = 1;
  { The controls. }
  MODE_CONTROLS = 2;
  { The books of the books folder. }
  MODE_BOOKS = 3;
  { No books yet (a phone): where books come from (zip 341). }
  MODE_START = 4;
  { A note with one answer, OK (back to what was there). }
  MODE_NOTE = 5;
  { About: OK, Licences (zip 344). }
  MODE_ABOUT = 6;
  { The licences' list (the outside components). }
  MODE_LICENCES = 7;
  { One licence, a page at a time. }
  MODE_LICENCE = 8;
  { The books folders (Android): each one, Add a folder, Back (zip 346). }
  MODE_FOLDERS = 9;
  { One books folder: take it off the library, or keep it. }
  MODE_FOLDER = 10;
  { Linking with BookManager: the panel (zip 357). }
  MODE_LINK = 11;
  { Remove the copy on this device: Remove / Keep (zip 444). }
  MODE_REMOVE = 12;
  { Select Library (zip 471): BookManager, Public, Back. }
  MODE_LIBRARIES = 13;
  { Download to (zip 501): the Books folders on the volumes there, Back. }
  MODE_DOWNLOAD_TO = 14;
  { The link site's panel (zip 638): its code, Pair with a 6-digit code,
    Cancel. }
  MODE_SITE = 15;
  { Sign out of the link site: Sign out / Keep (zip 638). }
  MODE_SIGN_OUT = 16;
  { Settings > Storage: the places and Book indexes (zip 669). }
  MODE_STORAGE = 17;
  { A storage place's own page (zip 669). }
  MODE_STORE_PLACE = 18;
  { Clear the cache here: Clear / Keep (zip 669). }
  MODE_STORE_CLEAR = 19;
  { Storage's Other drives: the places found that are off (zip 676). }
  MODE_STORE_OTHERS = 20;
  { This book > Move to...: the places with room for it (zip 685). }
  MODE_MOVE_TO = 21;
  { Reading mode's list (zip 705): Normal, Learning, Bedtime, Recall. }
  MODE_READ_MODES = 22;
  { Recall's list: the Bedtime bookmarks (zip 705). }
  MODE_RECALL = 23;
  { The reading modes as the menus name them (zip 705, ui-design 6b). }
  READ_MODE_NAMES: array[0..3] of string = ('Normal', 'Learning', 'Bedtime', 'Recall');
  { Bedtime: the bookmarks kept (the owner: "the last 12"). }
  BED_MARKS_KEPT = 12;
  { Bedtime: the least time between two bookmarks, s (the owner: "a
    minimum of 2 minutes between recording new bookmarks"). }
  BED_MARK_GAP_S = 120;
  { The Storage page's row Book indexes (FStoreRows; a place is its
    index). }
  STORE_ROW_INDEXES = -1;
  { The Storage page's Back. }
  STORE_ROW_BACK = -2;
  { The Storage page's Other drives (zip 676). }
  STORE_ROW_OTHERS = -3;
  { A place's page's rows (FPlaceRows): Use this place. }
  PLACE_ROW_ON = 0;
  { Downloads up to. }
  PLACE_ROW_DOWNLOADS = 1;
  { Cache up to. }
  PLACE_ROW_CACHE = 2;
  { Move up. }
  PLACE_ROW_UP = 3;
  { Move down. }
  PLACE_ROW_LATER = 4;
  { Clear the cache here. }
  PLACE_ROW_CLEAR = 5;
  { Back. }
  PLACE_ROW_BACK = 6;
  { The link site's panel's rows (FSiteRows): Open in browser (a
    desktop: the site's page with the code in it). }
  SITE_ROW_OPEN = 0;
  { Pair with a 6-digit code (the link panel, StartLink). }
  SITE_ROW_SIX = 1;
  { Try again (the site could not be asked, or the code ran out). }
  SITE_ROW_AGAIN = 2;
  { Cancel. }
  SITE_ROW_CANCEL = 3;
  { Done (in an account). }
  SITE_ROW_DONE = 4;
  { What the link site knows this program as (TLinkSite's app). }
  SITE_APP = 'EpubReader';
  { A BookManager that could not be paired by ticket (no tickets, another
    account, the site not reached) is tried again after this long, ms. }
  TICKET_RETRY_MS = 300000;
  { The web library shown is asked for its list again this often until
    it answers, ms (the Apple TV's minute). }
  WEB_LOOK_MS = 60000;
  { The link panel's rows (FLinkRows, zip 437): Look on this network /
    Stop looking (zip 673; it was Address... - an iPhone / iPad typed
    BookManager's address in the system's dialog, every reader in 671 -
    672). }
  LINK_ROW_ADDRESS = 0;
  { Refuse (a code shown). }
  LINK_ROW_REFUSE = 1;
  { Cancel. }
  LINK_ROW_CANCEL = 2;
  { Done. }
  LINK_ROW_DONE = 3;
  { A BookManager's row (FLinkRowIds has its id; zip 675). }
  LINK_ROW_MANAGER = 4;
  { An unpaired BookManager's box: Pair through the link site. }
  LINK_ROW_SITE = 5;
  { An unpaired BookManager's box, in an account: Try again now (its
    ticket). }
  LINK_ROW_TICKET = 6;
  { An unpaired BookManager's box: Back to the list. }
  LINK_ROW_BACK = 7;
  { A TV: a held key (OK, Play / Pause, Menu) coming down again within
    this many ms of its last coming down is a repeat, not a press (zip
    394; a key up lost: after this, a press). }
  TV_KEY_HELD_MS = 2000;
  { A TV: the same key coming down within this many ms of coming up is
    not a press (the Shield's Play / Pause: 98 ms, zip 393's log). }
  TV_KEY_AGAIN_MS = 300;
  { A TV, the library: OK held this long (ms) opens the menu; let go
    before, it opens the book (zip 396). }
  TV_OK_HOLD_MS = 700;
  { A TV: how long the remote's picture shows at a press, ms (zip 507). }
  REMOTE_PRESS_MS = 1500;
  { The remote whose pictures a TV shows (tools/render_remote.py's
    prefix: <REMOTE_MODEL>-<button>.png) - the Fire TV's on every TV for
    now (owner 2026-11-30 13:19). }
  REMOTE_MODEL = 'firetv';
  { The pictures' folder in the app's own files (the .dproj deploys them
    to assets\internal\remote; System.StartUpCopy copies them there). }
  REMOTE_FOLDER = 'remote';
  { The Remote page's picture: this share of the window's height (zip
    509; the menu leaves room for it on the left since zip 510). }
  REMOTE_HELP_SHARE = 0.7;
  { The Remote page: the gap around its picture, px. }
  REMOTE_HELP_EDGE = 24;
  { The Controls page (zip 628: the picture ABOVE the rows - the pads and
    the keyboard are wide, the TV's remote tall): its box this share of
    the window's width ... }
  CONTROLS_SHARE = 0.8;
  { ... and no wider than this many times the window's height (a 21:9
    screen) ... }
  CONTROLS_ASPECT = 1.3;
  { ... its picture at most this share of the window's height (the rows
    have the rest and scroll). }
  CONTROLS_PIC_HIGH = 0.42;
  { The box's padding (uPadMenu's PAD): the picture's room is the box's
    width less twice this. }
  CONTROLS_BOX_PAD = 20;
  { How often the picture looks at the row selected, ms. }
  KEYS_HELP_MS = 100;
  { The pad's Controls page: a row with two buttons shows them in turn,
    each this long, ms (zip 622). }
  PAD_PIC_TURN_MS = 900;
  { How far up from the program the pictures are looked for in a build
    run from the repository (Win64\Debug\ ... - art/pads/render). }
  PAD_PIC_LEVELS = 6;
  { The downloads' bar is brought up to date this often, ms (zip 512). }
  DOWNLOAD_TICK_MS = 500;
  { About's rows. }
  ABOUT_OK = 0;
  { ... }
  ABOUT_LICENCES = 1;
  { A licence's page, characters (the menu's box does not scroll: a
    phone shows about this much). }
  LICENCE_PAGE_CHARS = 700;
  { The stick's scrolling at full tilt, units a second. }
  PAD_SCROLL_SPEED = 1500;
  { The stick's dead zone. }
  PAD_STICK_DEAD = 0.15;
  { macOS: full screen asked for while the window is being made does not
    stay (the owner's Mac, 2026-12-03, Big Picture: full screen for 50 ms,
    then the window again - as EpubBuilder's of 2026-11-22, zip 247), so
    it is asked for through Cocoa once the window is there (uMacWindow). }
  PAD_FULL_AGAIN = {$IFDEF MACOS} True {$ELSE} False {$ENDIF};
  { Looked at this often, PAD_FULL_MS apart: the Mac's full screen the
    first times, the window over the whole screen the last; then left
    alone (the user may have left full screen on purpose). }
  PAD_FULL_TRIES = 4;
  { Between two looks, ms. }
  PAD_FULL_MS = 1500;
  { The first look comes this soon after the pad's timer starts, ms (zip
    597: 596's 1500 left the window on show for a second and a half). }
  PAD_FULL_FIRST_MS = 300;
  { Full screen once and found out of it again (the Mac's log of
    2026-12-03: a key, and FMX had the window back - Esc leaves FMX's full
    screen): the tries begin anew, this often at most in one run. Big
    Picture has no use for a window. }
  PAD_FULL_ROUNDS = 20;
  // The tool bar's icons: SVG path data in a 24 by 24 box (Sprite3D's
  // transport icons; the folder is new). FMX.Objects' TPath (the shape)
  // hides System.IOUtils' TPath (file names): both are written qualified.
  { Previous document: bar and two triangles pointing left. }
  ICON_FIRST = 'M5 6h2v12H5z M8 12l6-6v12z M14 12l6-6v12z';
  { Previous clip: triangle left and bar. }
  ICON_PREVIOUS = 'M7 12l7-6v12z M15 6h2v12h-2z';
  { Play: triangle right. }
  ICON_PLAY = 'M8 5v14l11-7z';
  { Pause: two bars. }
  ICON_PAUSE = 'M6 5h4v14H6z M14 5h4v14h-4z';
  { Next clip: bar and triangle right. }
  ICON_NEXT = 'M7 6h2v12H7z M10 6v12l7-6z';
  { Next document: two triangles right and bar. }
  ICON_LAST = 'M4 6v12l6-6z M10 6v12l6-6z M17 6h2v12h-2z';
  { Dark mode: a crescent moon. }
  ICON_DARK = 'M15 3C10 3 6 7 6 12s4 9 9 9c-3-2-5-5-5-9s2-7 5-9z';
  { The menu: three lines. }
  ICON_MENU = 'M4 6h16v2H4z M4 11h16v2H4z M4 16h16v2H4z';
  { A page back: an arrow head left. }
  ICON_PAGE_BACK = 'M15 5l2 2-5 5 5 5-2 2-7-7z';
  { A page on: an arrow head right. }
  ICON_PAGE_ON = 'M9 5l7 7-7 7-2-2 5-5-5-5z';
  { Icon box, px. }
  ICON_SIZE = 24;
  { The touch library: a cover is about this wide (the columns come from
    the window's width). }
  TOUCH_COVER_WIDTH = 130;
  { A desktop's library (zip 559, owner 2026-12-03 04:41: "We'll need a
    base number of columns, for example 8, that work on a FullHD / 4k
    screen in full screen"): the columns across a library as wide for
    its height as LIB_COLS_ASPECT. A wider one has more, a narrower one
    fewer, in proportion - so a cover is the same share of the height
    whatever the window's size. }
  LIB_COLS_BASE = 8;
  { The shape LIB_COLS_BASE is for: width / height, 16 : 9. }
  LIB_COLS_ASPECT = 16 / 9;
  { The fewest columns (the large cover takes two). }
  LIB_COLS_MIN = 3;
  { A desktop's library has no more columns than leave each this wide
    (zip 594): 8 across a Full HD screen as before (237 each), 5 across
    a Steam Deck's 1280 (the owner's screenshots of 7 there: "Might need
    to be less columns"), fewer in a small window whatever its shape. }
  LIB_COL_MIN_WIDTH = 230;
  { The most columns the user can set (Settings' Columns; zip 595). }
  LIB_COLS_MAX = 12;
  { A desktop: the width kept clear for the scroll box's bar, px. }
  LIB_SCROLL_BAR = 20;
  { A desktop: this long after the start an empty BookManager library
    still says it is looking, ms (the Pi was heard 0.1 s after the
    library was first drawn - "none is heard" flashed by; zip 562). }
  LIB_LOOK_MS = 5000;
  { A finger that moved less than this between down and up tapped. }
  TAP_SLOP = 12;
  { A finger held at least this long, ms, on a cover of the library
    selects the book and opens its menu; a shorter tap opens it (owner
    2026-11-29 19:39: "Tap = open book, Hold = open menu for book (this is
    true for Android as well)", 19:40 "Only library screen" - zip 476;
    before, a tap selected and a hold opened - zips 445 / 447, the 0.25 s
    owner 2026-11-28 15:22). }
  LONG_PRESS_MS = 250;
  { A cover that takes longer than this, ms, is told of in the log. }
  SLOW_COVER_MS = 100;
  { The line at the library's foot, its height. }
  LIB_NOTE_HEIGHT = 30;
  { A touch build: the window is drawn once more before a book is opened
    (the library says "Opening ..."), ms. }
  TOUCH_OPEN_DELAY = 120;
  { A touch build: between two new books read into the library, ms - the
    window is drawn in it. }
  SCAN_STEP_MS = 60;
  { The touch bar's height (Android's least for something touched is 48). }
  TOUCH_BAR_HEIGHT = 56;
  { Space round each of the touch bar's buttons. }
  TOUCH_BUTTON_GAP = 3;
  { Text size on a phone: a tap on the menu's row goes up to this ... }
  TOUCH_SIZE_MAX = 40;
  { ... and then round to this. }
  TOUCH_SIZE_MIN = 12;
  { Slowest speed: FFmpegAPI's player (one atempo filter) goes down to 0.5. }
  SPEED_MIN = 0.5;
  { Fastest speed (owner: 2x "sounds silly"; the player goes to 2). }
  SPEED_MAX = 1.5;
  { Speed slider and [ / ] keys step. }
  SPEED_STEP = 0.1;
  { The slider must rest this long before the player gets the speed, ms
    (a drag, a held [ / ] key: applied once, at the end). }
  SPEED_SETTLE_MS = 300;
  { Step unit (StepUnit): a phrase - the words between two marks of
    punctuation (, ; : . ! ? ) or a dash), Learn to read only: whole
    sentences are often too much prose for a learner (owner). Word steps
    were tried and dropped (owner: "phrase works well, drop word"); a
    click picks the unit its word is in. }
  UNIT_PHRASE = 0;
  { Step unit: a sentence. }
  UNIT_SENTENCE = 1;
  { Step unit: a paragraph. }
  UNIT_PARAGRAPH = 2;
  { Learn to read: sound added before a unit said on its own, s. 0: with
    40 ms a single word took in the end of the word before (owner). }
  SAY_PAD_BEFORE = 0;
  { Learn to read: sound added after it, s (0, as above: the next word's
    start was heard). }
  SAY_PAD_AFTER = 0;
  { Previous goes to the sentence before when the one being read started
    less than this long ago, s. }
  BACK_GRACE = 1.5;
  { Library: space between tiles and round the grid, px. }
  COVER_GAP = 16;
  { Library: the app back in front this soon after the books were listed
    (the start's own BecameActive, 0.65 s after the first showing on the
    Shield) lists nothing again, ms (zip 535). }
  LIBRARY_FRESH_MS = 3000;
  { Library: the frame round the chosen cover - yellow in light and dark
    (owner 2026-11-30 20:18: the text colour it was "often clashes with
    the books border"). }
  COVER_SEL_COLOR = $FFFFD400;
  { Dark mode: page. }
  DARK_PAGE = $FF1E1E1E;
  { Dark mode: text. }
  DARK_TEXT = $FFD8D8D8;
  { Dark mode: highlight (dark amber: light text stays readable on it). }
  DARK_HIGHLIGHT = $FF6B5310;
  { Dark mode: the phrase / sentence being read, under the word (a dark
    blue the amber word stands out on). }
  DARK_UNIT_HIGHLIGHT = $FF2A3850;
  { The phrase / sentence being read, under the word (pale blue). }
  UNIT_HIGHLIGHT = $FFDCE8F7;
  { Dark mode: background of notes (footnotes). }
  DARK_NOTE = $FF2C2C34;
  { Dark mode: links. }
  DARK_LINK = $FF7AB8FF;
  { Dark mode: window and contents panel. }
  DARK_PANEL = $FF2B2B2B;
  { Dark mode: panel text. }
  DARK_PANEL_TEXT = $FFE0E0E0;
  { Learn to read: tool bar band. }
  LEARN_BAR = $FFBFE8C6;
  { Learn to read: highlight (green, where reading uses amber). }
  LEARN_HIGHLIGHT = $FF8FDC9E;
  { Learn to read, dark mode: tool bar band. }
  LEARN_BAR_DARK = $FF1E5A2C;
  { Learn to read, dark mode: highlight (light text stays readable). }
  LEARN_HIGHLIGHT_DARK = $FF2F6E3C;
  { Books shown in File > Recently Opened: the first of the library's. }
  RECENT_MAX = 10;
  { Added to the window title in Learn to read. }
  LEARN_TITLE = ' - LEARN TO READ';
  { Button width, px. }
  BUTTON_WIDTH = 36;

var
  { The window is closing: a link site's answer that comes after is
    dropped (zip 638 - AskSite's and SiteSignOut's threads). }
  GSiteGone: Boolean = False;

function TfrmMain.AddIconButton(const AIcon, AHint: string; AOnClick: TNotifyEvent): TButton;
var
  Icon: FMX.Objects.TPath;
begin
  Result := TButton.Create(Self);
  Result.Parent := layTop;
  // left-aligned controls are ordered by their X: each goes after the last
  Result.Position.X := layTop.ChildrenCount * 1000;
  Result.Align := TAlignLayout.Left;
  Result.Width := BUTTON_WIDTH;
  Result.Margins.Left := 2;
  Result.Margins.Top := 6;
  Result.Margins.Bottom := 6;
  Result.Text := '';
  Result.Hint := AHint;
  Result.ShowHint := True;
  Result.OnClick := AOnClick;
  Result.OnApplyStyleLookup := IconButtonApplyStyle;
  Icon := FMX.Objects.TPath.Create(Self);
  Icon.Parent := Result;
  Icon.Align := TAlignLayout.Center;
  Icon.Width := ICON_SIZE;
  Icon.Height := ICON_SIZE;
  Icon.WrapMode := TPathWrapMode.Original;
  Icon.Data.Data := AIcon;
  Icon.Stroke.Kind := TBrushKind.None;
  Icon.Fill.Color := TAlphaColors.Black;   // the style's colour once styled
  Icon.HitTest := False;
  Result.TagObject := Icon;
end;

function TfrmMain.AddTextButton(const AText, AHint: string; AOnClick: TNotifyEvent): TButton;
begin
  Result := TButton.Create(Self);
  Result.Parent := layTop;
  Result.Position.X := layTop.ChildrenCount * 1000;
  Result.Align := TAlignLayout.Left;
  Result.Width := BUTTON_WIDTH;
  Result.Margins.Left := 2;
  Result.Margins.Top := 6;
  Result.Margins.Bottom := 6;
  Result.Text := AText;
  Result.Hint := AHint;
  Result.ShowHint := True;
  Result.OnClick := AOnClick;
end;

procedure TfrmMain.IconButtonApplyStyle(Sender: TObject);
var
  Button: TButton;
begin
  Button := Sender as TButton;
  if Button.TagObject is FMX.Objects.TPath then
    FMX.Objects.TPath(Button.TagObject).Fill.Color := Button.ResultingTextSettings.FontColor;
end;

procedure TfrmMain.SetIcon(AButton: TButton; const AIcon: string);
begin
  if (AButton <> nil) and (AButton.TagObject is FMX.Objects.TPath) then
    FMX.Objects.TPath(AButton.TagObject).Data.Data := AIcon;
end;

procedure TfrmMain.BuildLibraryBar;
var
  Sort: TLibrarySort;

  { A button of the bar, AWidth wide, after the last one. }
  function BarButton(const AText, AHint: string; AWidth: Single; AOnClick: TNotifyEvent): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := layLibBar;
    // left-aligned controls are ordered by their X (AddIconButton)
    Result.Position.X := layLibBar.ChildrenCount * 1000;
    Result.Align := TAlignLayout.Left;
    Result.Width := AWidth;
    Result.Margins.Left := 4;
    Result.Margins.Top := 6;
    Result.Margins.Bottom := 6;
    Result.Text := AText;
    Result.Hint := AHint;
    Result.ShowHint := True;
    Result.OnClick := AOnClick;
  end;

begin
  layLibBar := TLayout.Create(Self);
  layLibBar.Parent := Self;
  layLibBar.Align := TAlignLayout.Top;
  layLibBar.Height := layTop.Height;
  layLibBar.Visible := False;
  // (no Back to the book since zip 577: a book is opened by its cover -
  // the open book's too)
  btnLibSelect := BarButton('Select library...', 'Downloaded, Cached, BookManager or the Public library', 120,
    miSelectLibraryClick);
  btnLibOpen := BarButton('Open a book...', 'Open a book from a file (Ctrl+O)', 120, btnOpenClick);
  cbLibSort := TComboBox.Create(Self);
  cbLibSort.Parent := layLibBar;
  cbLibSort.Position.X := layLibBar.ChildrenCount * 1000;
  cbLibSort.Align := TAlignLayout.Left;
  cbLibSort.Width := 110;
  cbLibSort.Margins.Left := 8;
  cbLibSort.Margins.Top := 9;
  cbLibSort.Margins.Bottom := 9;
  cbLibSort.Hint := 'The library''s order';
  cbLibSort.ShowHint := True;
  for Sort := Low(TLibrarySort) to High(TLibrarySort) do
    cbLibSort.Items.Add(LIBRARY_SORT_NAMES[Sort]);
  cbLibSort.ItemIndex := Ord(FLibrarySort);
  cbLibSort.OnChange := cbLibSortChange;
  lblLibBarTitle := TLabel.Create(Self);
  lblLibBarTitle.Parent := layLibBar;
  lblLibBarTitle.Position.X := layLibBar.ChildrenCount * 1000;
  lblLibBarTitle.Align := TAlignLayout.Client;
  lblLibBarTitle.Margins.Left := 12;
  lblLibBarTitle.TextSettings.WordWrap := False;
  lblLibBarTitle.Text := '';
end;

procedure TfrmMain.cbLibSortChange(Sender: TObject);
begin
  // (DrawLibrary sets the box to the order kept: nothing to do then)
  if (cbLibSort.ItemIndex < 0) or (cbLibSort.ItemIndex > Ord(High(TLibrarySort))) or
    (TLibrarySort(cbLibSort.ItemIndex) = FLibrarySort) then
    Exit;
  SetLibrarySort(TLibrarySort(cbLibSort.ItemIndex));
end;

procedure TfrmMain.tmLibLookTimer(Sender: TObject);
begin
  tmLibLook.Enabled := False;
  // "Looking for BookManager..." has had its time: why it is empty now
  // (a desktop - a touch build's empty library is its box of rows); and
  // the covers still under a spinner are unavailable, or gone (zip 569:
  // listed again, so a file gone that no library lists is taken off)
  if not LibraryShowing or FOpening then
    Exit;
  if FLibChecking > 0 then
    ShowLibrary
  else if lblLibrary.Visible and not TouchBuild then
    RedrawLibrary;
end;

procedure TfrmMain.MarkChecking(AImg: TImage);
var
  Shade: TRectangle;
  Spin: TAniIndicator;
begin
  // a pale veil, not "Unavailable"'s dark shade: the cover is still to
  // be seen through it, and the style's dark spinner shows on it
  Shade := TRectangle.Create(AImg);
  Shade.Parent := AImg;
  Shade.Align := TAlignLayout.Client;
  Shade.Fill.Color := $A0FFFFFF;
  Shade.Stroke.Kind := TBrushKind.None;
  Shade.HitTest := False;
  Spin := TAniIndicator.Create(Shade);
  Spin.Parent := Shade;
  Spin.Align := TAlignLayout.Center;
  if FTV then
  begin
    Spin.Width := 64;
    Spin.Height := 64;
  end
  else
  begin
    Spin.Width := 40;
    Spin.Height := 40;
  end;
  Spin.HitTest := False;
  Spin.Enabled := True;
end;

procedure TfrmMain.BuildToolBar;
begin
  recLearn := TRectangle.Create(Self);
  recLearn.Parent := layTop;
  recLearn.Align := TAlignLayout.Contents;
  recLearn.HitTest := False;
  recLearn.Stroke.Kind := TBrushKind.None;
  recLearn.Fill.Color := LEARN_BAR;
  recLearn.Visible := False;
  recLearn.SendToBack;
  // the library (zip 562: File > Library is gone - owner 05:45 "Remove")
  btnLibrary := AddTextButton('Library', 'The library: every book', miLibraryClick);
  btnLibrary.Width := 64;
  btnPrev := AddIconButton(ICON_FIRST, 'Previous chapter (the audio follows)', btnPrevClick);
  btnPrevClip := AddIconButton(ICON_PREVIOUS, 'Previous sentence', btnPrevClipClick);
  btnPlay := AddIconButton(ICON_PLAY, 'Play / pause (P)', btnPlayClick);
  btnNextClip := AddIconButton(ICON_NEXT, 'Next sentence', btnNextClipClick);
  btnNext := AddIconButton(ICON_LAST, 'Next chapter (the audio follows)', btnNextClick);
  // what previous / next step by
  cbStep := TComboBox.Create(Self);
  cbStep.Parent := layTop;
  cbStep.Position.X := layTop.ChildrenCount * 1000;
  cbStep.Align := TAlignLayout.Left;
  cbStep.Width := 110;
  cbStep.Margins.Left := 4;
  cbStep.Margins.Top := 9;
  cbStep.Margins.Bottom := 9;
  cbStep.Hint := 'What previous / next step by';
  cbStep.ShowHint := True;
  FillSteps;
  cbStep.OnChange := cbStepChange;
  btnLearn := AddTextButton('Abc', 'Learn to read (L): Next / Previous say one phrase, sentence or ' +
    'paragraph and stop; click a word for its phrase; Play or R says it again', btnLearnClick);
  btnLearn.StaysPressed := True;
  // playing speed: the pitch stays (FFmpeg's atempo)
  lblSpeed := TLabel.Create(Self);
  lblSpeed.Parent := layTop;
  lblSpeed.Position.X := layTop.ChildrenCount * 1000;
  lblSpeed.Align := TAlignLayout.Left;
  lblSpeed.Width := 40;
  lblSpeed.Margins.Left := 8;
  lblSpeed.TextSettings.HorzAlign := TTextAlign.Trailing;
  lblSpeed.Text := '1.0x';
  lblSpeed.HitTest := True;
  lblSpeed.Hint := 'Playing speed - click for 1x';
  lblSpeed.ShowHint := True;
  lblSpeed.OnClick := lblSpeedClick;
  tbSpeed := TTrackBar.Create(Self);
  tbSpeed.Parent := layTop;
  tbSpeed.Position.X := layTop.ChildrenCount * 1000;
  tbSpeed.Align := TAlignLayout.Left;
  tbSpeed.Width := 110;
  tbSpeed.Margins.Left := 4;
  tbSpeed.Margins.Right := 4;
  tbSpeed.Margins.Top := 12;
  tbSpeed.Margins.Bottom := 12;
  tbSpeed.Min := SPEED_MIN;
  tbSpeed.Max := SPEED_MAX;
  tbSpeed.Frequency := SPEED_STEP;
  tbSpeed.Value := 1;
  tbSpeed.Hint := 'Playing speed, 0.5x - 1.5x ([ slower, ] faster)';
  tbSpeed.ShowHint := True;
  tbSpeed.OnChange := tbSpeedChange;
  FPendingSpeed := 1;
  tmSpeed := TTimer.Create(Self);
  tmSpeed.Enabled := False;
  tmSpeed.Interval := SPEED_SETTLE_MS;
  tmSpeed.OnTimer := tmSpeedTimer;
  btnSmaller := AddTextButton('A-', 'Smaller text (Ctrl+Minus)', btnSmallerClick);
  btnLarger := AddTextButton('A+', 'Larger text (Ctrl+Plus)', btnLargerClick);
  btnDark := AddIconButton(ICON_DARK, 'Dark mode (D)', btnDarkClick);
  lblStatus.Position.X := layTop.ChildrenCount * 1000;   // after the buttons
end;

procedure TfrmMain.BuildTouchBar;

  { A button of the bar: AddIconButton's, moved from the tool bar. }
  function Add(const AIcon: string; AOnClick: TNotifyEvent): TButton;
  begin
    Result := AddIconButton(AIcon, '', AOnClick);
    Result.Align := TAlignLayout.None;
    Result.Parent := layTouch;
    Result.Position.X := Length(FTouchButtons) * 1000;
    Result.Align := TAlignLayout.Left;
    Result.Margins.Rect := TRectF.Create(TOUCH_BUTTON_GAP, TOUCH_BUTTON_GAP + 1, TOUCH_BUTTON_GAP,
      TOUCH_BUTTON_GAP + 1);
    Result.ShowHint := False;
    FTouchButtons := FTouchButtons + [Result];
  end;

begin
  layTouch := TLayout.Create(Self);
  layTouch.Parent := Self;
  layTouch.Align := TAlignLayout.Bottom;
  layTouch.Height := TOUCH_BAR_HEIGHT;
  Add(ICON_MENU, btnTouchMenuClick);
  Add(ICON_PAGE_BACK, btnTouchPageBackClick);
  btnTouchPrevClip := Add(ICON_PREVIOUS, btnPrevClipClick);
  btnTouchPlay := Add(ICON_PLAY, btnPlayClick);
  btnTouchNextClip := Add(ICON_NEXT, btnNextClipClick);
  Add(ICON_PAGE_ON, btnTouchPageOnClick);
  layTouch.OnResized := layTouchResized;
  layTouchResized(nil);
end;

procedure TfrmMain.layTouchResized(Sender: TObject);
var
  I: Integer;
  W: Single;
begin
  if (layTouch = nil) or (Length(FTouchButtons) = 0) then
    Exit;
  W := layTouch.Width / Length(FTouchButtons) - 2 * TOUCH_BUTTON_GAP;
  if W < BUTTON_WIDTH then
    W := BUTTON_WIDTH;
  for I := 0 to High(FTouchButtons) do
    FTouchButtons[I].Width := W;
end;

procedure TfrmMain.btnTouchMenuClick(Sender: TObject);
begin
  if FPadMenu = nil then
    Exit;
  if FPadMenu.Showing then
    FPadMenu.Hide
  else
    ShowPadMenu;
end;

procedure TfrmMain.btnTouchPageBackClick(Sender: TObject);
begin
  if (EpubUnum1.Book <> nil) and not LibraryShowing then
    View1.Page(False);
end;

procedure TfrmMain.btnTouchPageOnClick(Sender: TObject);
begin
  if (EpubUnum1.Book <> nil) and not LibraryShowing then
    View1.Page(True);
end;

procedure TfrmMain.TouchMenuStep(AIndex, ADelta: Integer);
begin
  case AIndex of
    MENU_SIZE:
      if ADelta < 0 then
      begin
        if View1.FontSize <= TOUCH_SIZE_MIN then
          View1.FontSize := TOUCH_SIZE_MAX
        else
          View1.FontSize := View1.FontSize - SIZE_STEP;
      end
      else if View1.FontSize >= TOUCH_SIZE_MAX then
        View1.FontSize := TOUCH_SIZE_MIN
      else
        View1.FontSize := View1.FontSize + SIZE_STEP;
    MENU_SPEED:
      if ADelta < 0 then
      begin
        if tbSpeed.Value <= SPEED_MIN + SPEED_STEP / 2 then
          tbSpeed.Value := SPEED_MAX
        else
          tbSpeed.Value := tbSpeed.Value - SPEED_STEP;
      end
      else if tbSpeed.Value >= SPEED_MAX - SPEED_STEP / 2 then
        tbSpeed.Value := SPEED_MIN
      else
        tbSpeed.Value := tbSpeed.Value + SPEED_STEP;
  else
    Exit;
  end;
  SetMainValue(AIndex);
end;

procedure TfrmMain.FormSafeAreaChanged(Sender: TObject; const AInsets: TRectF);
begin
  DebugLog(Format('safe area: the edges lose left %.0f, top %.0f, right %.0f, bottom %.0f', [AInsets.Left,
    AInsets.Top, AInsets.Right, AInsets.Bottom]));
  Padding.Rect := AInsets;
end;

procedure TfrmMain.StartSound;
begin
  DebugLog('sound: making the player');
  try
    // the platform's player (uPlayer): on a desktop any FFmpeg 8 build -
    // GPL or LGPL (owner): the licence is in its description
    FPlayer := ReaderPlayerCreate;
    FSoundNote := FPlayer.Note;
    DebugLog('sound: ' + FPlayer.Description);
    {$IF Defined(POSIX) and not Defined(ANDROID) and not Defined(IOS)}
    WriteLn(ErrOutput, FPlayer.Description);
    {$ENDIF}
  except
    on E: Exception do
    begin
      DebugLog('sound: none - ' + E.Message);
      FreeAndNil(FPlayer);
      FSoundNote := 'No sound: ' + E.Message;
    end;
  end;
  {$IFDEF IOS}
  // the lock screen and Control Centre: the book read aloud shown, their
  // buttons sent here (uNowPlaying, zip 439)
  if FPlayer <> nil then
    DebugLog('lock screen: ' + NowPlayingStart(NowPlayingCommand));
  {$ENDIF}
end;

procedure TfrmMain.BuildMenu;

  { A menu item under AParent. }
  function Item(AParent: TFmxObject; const AText: string; AOnClick: TNotifyEvent): TMenuItem;
  begin
    Result := TMenuItem.Create(Self);
    Result.Parent := AParent;
    // the key after a tab: the native menus show it at the right; FMX's own
    // bar (Linux) would draw the tab, so it gets spaces
    {$IF Defined(LINUX) and not Defined(ANDROID)}
    Result.Text := StringReplace(AText, #9, '    ', []);
    {$ELSE}
    Result.Text := AText;
    {$ENDIF}
    Result.OnClick := AOnClick;
  end;

var
  M, S: TMenuItem;
  Sort: TLibrarySort;
  High_: THighlightUnit;
  Bar: TFmxObject;
  {$IFDEF MSWINDOWS}
  G: TMenuItem;
  I: Integer;
  {$ENDIF}
begin
  {$IF Defined(LINUX) and not Defined(ANDROID)}
  mnuBar := TMenuBar.Create(Self);
  mnuBar.Parent := Self;
  mnuBar.Position.Y := -1;   // above the tool bar
  mnuBar.Align := TAlignLayout.Top;
  // Big Picture: no menu bar (the items are still made - code uses them)
  mnuBar.Visible := not SteamBigPicture;
  Bar := mnuBar;
  {$ELSE}
  mnuMain := TMainMenu.Create(Self);
  // Big Picture: no menu bar - the menu is not put on the form (its items
  // are still made: code uses them); keys and the tool bar do the rest
  if not MenuLayout then
    mnuMain.Parent := Self;
  Bar := mnuMain;
  {$ENDIF}
  M := Item(Bar, '&File', nil);
  Item(M, '&Open...'#9'Ctrl+O', btnOpenClick);
  // (File > Library: gone in zip 562 - the tool bar's Library button and
  // the library bar's Back to the book do it)
  // Downloaded or Public (zip 484)
  Item(M, '&Select library...', miSelectLibraryClick);
  S := Item(M, 'Library &order', nil);
  for Sort := Low(TLibrarySort) to High(TLibrarySort) do
  begin
    miSort[Sort] := Item(S, '&' + LIBRARY_SORT_NAMES[Sort], miSortClick);
    miSort[Sort].Tag := Ord(Sort);
    miSort[Sort].IsChecked := Sort = FLibrarySort;
  end;
  miRecent := Item(M, '&Recently Opened', nil);
  // a debugging aid: only with "debug": true in the settings file
  miNotes := Item(M, 'Go to &Footnote', nil);
  miNotes.Enabled := False;
  miNotes.Visible := False;
  Item(M, '-', nil);
  Item(M, 'E&xit', miExitClick);
  M := Item(Bar, '&Edit', nil);
  Item(M, '&Find...'#9'Ctrl+F', miFindClick);
  Item(M, 'Find &next'#9'F3', miFindNextClick);
  Item(M, 'Find &previous'#9'Shift+F3', miFindPreviousClick);
  M := Item(Bar, '&View', nil);
  // (their keys D and L left the page in zip 607)
  miDark := Item(M, '&Dark mode', btnDarkClick);
  miLearn := Item(M, '&Learn to read', btnLearnClick);
  S := Item(M, '&Highlight', nil);
  for High_ := Low(THighlightUnit) to High(THighlightUnit) do
  begin
    miHigh[High_] := Item(S, '&' + HIGHLIGHT_NAMES[High_], miHighClick);
    miHigh[High_].Tag := Ord(High_);
  end;
  Item(S, '-', nil);
  miHighTrailing := Item(S, '&Trailing (up to the word)', miHighTrailingClick);
  miHighWord := Item(S, 'W&ord in its own colour', miHighWordClick);
  CheckHighlightMenu;
  Item(M, '-', nil);
  Item(M, '&Larger text'#9'Ctrl+Plus', btnLargerClick);
  Item(M, '&Smaller text'#9'Ctrl+Minus', btnSmallerClick);
  Item(M, '-', nil);
  Item(M, '&Cover of this book...', miCoverClick);
  // where the text and the narration disagree (zip 552): the desktop's
  // window; phones and tablets have no such window yet
  miDifferences := Item(M, 'D&ifferences...', miDifferencesClick);
  miDifferences.Enabled := False;
  {$IF Defined(ANDROID) or Defined(IOS)}
  miDifferences.Visible := False;
  {$ENDIF}
  M := Item(Bar, '&Help', nil);
  Item(M, '&About EpubReader...', miAboutClick);
  {$IFDEF MSWINDOWS}
  // which GPU draws the page on a laptop with two: Windows' own setting
  // (Settings > System > Display > Graphics), read when the program starts
  Item(M, '-', nil);
  G := Item(M, '&Graphics (from the next start)', nil);
  miGpu[0] := Item(G, '&Windows decides', miGpuClick);
  miGpu[1] := Item(G, '&Power saving GPU', miGpuClick);
  miGpu[2] := Item(G, '&High performance GPU', miGpuClick);
  for I := 0 to 2 do
  begin
    miGpu[I].Tag := I;
    miGpu[I].IsChecked := Ord(GpuPreference) = I;
  end;
  {$ENDIF}
  BuildRecentMenu;
  // a menu made in code reaches the window (Windows' / macOS' own menu
  // bar) only when it is recreated - without this there was no menu
  RefreshMenu;
end;

procedure TfrmMain.miDifferencesClick(Sender: TObject);

  { ASeconds as h:mm:ss (m:ss under an hour). }
  function Clock(ASeconds: Double): string;
  var
    T: Integer;
  begin
    T := Max(0, Round(ASeconds));
    if T >= 3600 then
      Result := Format('%d:%.2d:%.2d', [T div 3600, (T div 60) mod 60, T mod 60])
    else
      Result := Format('%d:%.2d', [T div 60, T mod 60]);
  end;

var
  B: TEpubBook;
  D: TEpubDifferenceArray;
  Rows: TDiffRows;
  Row: TDiffRow;
  W, I, K, C, N: Integer;
  Next: Double;
  Text: string;
begin
  B := EpubUnum1.Book;
  if B = nil then
    Exit;
  D := B.Differences;
  if Length(D) = 0 then
    Exit;
  FDiffWords := B.DifferenceWords;
  FDiffBook := FBookFile;
  Rows := nil;
  for I := 0 to High(D) do
  begin
    Row := Default(TDiffRow);
    Row.Target := I;
    W := FDiffWords[I];
    if D[I].Kind = edkAudio then
      Row.Kind := drkAudio
    else
      Row.Kind := drkText;
    if W >= 0 then
    begin
      K := ChapterOfWord(W);
      if (K >= 0) and (K <= High(FChapterTitle)) then
        Row.Chapter := FChapterTitle[K];
    end;
    Row.Location := Clock(D[I].Start) + ' in ' + ExtractFileName(D[I].AudioPath);
    if (W >= 0) and (B.WordCount > 0) then
      Row.Location := Format('%d %%  -  %s', [W * 100 div B.WordCount, Row.Location]);
    if D[I].Kind = edkAudio then
    begin
      // its length: to the next clip of its file (the text read after it)
      Next := -1;
      for C := 0 to High(B.Clips) do
        if SameText(B.Clips[C].AudioPath, D[I].AudioPath) and (B.Clips[C].ClipBegin >= D[I].Start) and
          ((Next < 0) or (B.Clips[C].ClipBegin < Next)) then
          Next := B.Clips[C].ClipBegin;
      if Next > D[I].Start then
        Row.Size := Format('%d words, %s', [D[I].Words, Clock(Next - D[I].Start)])
      else
        Row.Size := Format('%d words', [D[I].Words]);
      Row.Words := D[I].Text;
    end
    else
    begin
      Row.Size := Format('%d words', [D[I].Words]);
      // the text's first words (the book has them)
      Text := '';
      if W >= 0 then
        for N := W to Min(W + 15, B.WordCount - 1) do
          Text := Text + ' ' + B.Words[N].Text;
      Row.Words := Trim(Text) + ' ...';
    end;
    Rows := Rows + [Row];
  end;
  // one window: the last one goes (it may be another book's)
  FreeAndNil(FDiffForm);
  FDiffForm := TDifferencesForm.CreateFor(Self, B.Title, Rows,
    procedure(ATarget: Integer)
    begin
      GoDifference(ATarget);
    end);
  FDiffForm.Show;
  DebugLog(Format('differences: %d places shown', [Length(Rows)]));
end;

procedure TfrmMain.GoDifference(AIndex: Integer);
var
  B: TEpubBook;
  W, C, Doc: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or not SameText(FDiffBook, FBookFile) or (AIndex < 0) or (AIndex > High(FDiffWords)) or
    (AIndex > High(B.Differences)) then
  begin
    DebugLog('differences: the window is of another book - not followed');
    Exit;
  end;
  W := FDiffWords[AIndex];
  if (W < 0) or (W >= B.WordCount) then
  begin
    DebugLog(Format('differences: place %d has no word in this book', [AIndex]));
    Exit;
  end;
  // Learn to read: the next step starts here (as GoChapter)
  FLearnFirst := -1;
  if B.Differences[AIndex].Kind = edkAudio then
  begin
    // the clip whose text was read just before the narration not in the
    // text: playing goes on from it
    for C := 0 to High(FClipFirst) do
      if (FClipFirst[C] >= 0) and (FClipFirst[C] <= W) and (W <= FClipLast[C]) then
      begin
        DebugLog(Format('differences: place %d (narration not in the text) - clip %d', [AIndex, C]));
        GoClip(C);
        Exit;
      end;
  end;
  // the text not read (or a place with no clip): its first word, shown;
  // nothing plays - Play starts with what is shown
  DebugLog(Format('differences: place %d - word %d', [AIndex, W]));
  StopPlaying;
  FClip := -1;
  FSeekClip := -1;
  Doc := B.Words[W].Document;
  if Doc <> View1.Document then
    View1.ShowDocument(Doc);
  View1.ScrollToWord(W);
  SyncToc(W);
  View1.ClearHighlight;
  UpdateControls;
end;

procedure TfrmMain.miCoverClick(Sender: TObject);
begin
  ShowCoverChoice(FBookFile);
end;

procedure TfrmMain.ShowCoverChoice(const ABookFile: string);
var
  B: TEpubBook;
  Options, More: TCoverOptionArray;
  O: TCoverOption;
  P, I, NameLen, ExtraLen: Integer;
  F: TStream;
  W: TStreamWindow;
  H: TBytes;
  E: TEpubZipEntry;
  NoAudio: TStringList;
  Audio: TStringList;
  Title, Author, Plain, BookFile: string;
  Mine: TCoverOption;
  Own: TEpubBook;
begin
  BookFile := ABookFile;
  Own := nil;
  if BookFile = '' then
  begin
    Say('No book open', 'Open a book first: its covers are shown then.');
    Exit;
  end;
  if (EpubUnum1.Book <> nil) and SameBook(BookFile, FBookFile) then
    B := EpubUnum1.Book
  else
  begin
    // one selected in the library: its package only, for its covers (zip
    // 447)
    try
      BookOpenPath(BookFile);
      try
        Own := TEpubBook.CreateHeader(BookFile);
      except
        BookRelease(BookFile);
        raise;
      end;
    except
      on Ex: Exception do
      begin
        DebugLog('cover: ' + BookFile + ' not read - ' + Ex.Message);
        Say('Not read', 'The book could not be read: ' + Ex.Message);
        Exit;
      end;
    end;
    B := Own;
  end;
  try
    Options := nil;
    Title := B.Title;
    // its own
    if B.CoverPath <> '' then
      try
        O.Data := B.ReadResource(B.CoverPath);
        if PictureType(O.Data) <> '' then
        begin
          O.Choice := 'book';
          O.Caption := 'The book''s own';
          Options := Options + [O];
        end;
      except
        on Ex: Exception do
          DebugLog('cover: the book''s picture - ' + Ex.Message);
      end;
    // the audiobook's: an audio file stored in the book, read where it lies
    Audio := B.AudioFiles;
    try
      for I := 0 to Audio.Count - 1 do
      begin
        P := B.Zip.IndexOf(Audio[I]);
        if P < 0 then
          Continue;
        E := B.Zip.Entries[P];
        // stored only (a book's audio is never compressed by EpubBuilder)
        if E.Method <> 0 then
          Continue;
        try
          F := OpenBookFile(B.FileName);
          try
            SetLength(H, 30);
            F.Position := E.LocalOffset;
            F.ReadBuffer(H[0], 30);
            NameLen := H[26] or (H[27] shl 8);
            ExtraLen := H[28] or (H[29] shl 8);
            W := TStreamWindow.Create(F, E.LocalOffset + 30 + NameLen + ExtraLen, E.Size);
            try
              if AudioCoverStream(W, ExtractFileExt(Audio[I]), O.Data) then
              begin
                O.Choice := 'audio';
                O.Caption := 'The audiobook''s';
                Options := Options + [O];
              end;
            finally
              W.Free;
            end;
          finally
            F.Free;
          end;
        except
          on Ex: Exception do
            DebugLog('cover: the audio''s picture - ' + Ex.Message);
        end;
        if (Length(Options) > 0) and (Options[High(Options)].Choice = 'audio') then
          Break;
      end;
    finally
      Audio.Free;
    end;
    // a picture put in the Covers folder for THIS book (named as it) - not
    // every other book's there, and no folder shown (owner 2026-11-27 21:40:
    // "The Book Cover option should not show path to cover or all other
    // books. Only in-book, audio, a generic or specially uploaded one";
    // zip 398)
    NoAudio := TStringList.Create;
    try
      More := CoverOptions(EpubUnumFolder(EU_COVERS), [ChangeFileExt(BookFileName(BookFile), ''), Title], nil,
        NoAudio);
    finally
      NoAudio.Free;
    end;
    for O in More do
      if SameText(ChangeFileExt(ExtractFileName(O.Choice), ''), ChangeFileExt(BookFileName(BookFile), '')) or
        ((Title <> '') and SameText(ChangeFileExt(ExtractFileName(O.Choice), ''), Title)) then
      begin
        Mine := O;
        Mine.Caption := 'Your picture for this book';
        Options := Options + [Mine];
      end;
    // a plain one: its title and author (always there)
    try
      Author := '';
      for I := 0 to B.Creators.Count - 1 do
        if I = 0 then
          Author := B.Creators[I]
        else
          Author := Author + ', ' + B.Creators[I];
      Plain := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetTempPath, 'epubreader-plain-cover.png');
      if Title <> '' then
        SaveTextCover(Plain, Title, Author)
      else
        SaveTextCover(Plain, ChangeFileExt(BookFileName(BookFile), ''), Author);
      Mine.Data := TFile.ReadAllBytes(Plain);
      System.SysUtils.DeleteFile(Plain);
      Mine.Choice := 'plain';
      Mine.Caption := 'A plain one';
      Options := Options + [Mine];
    except
      on Ex: Exception do
        DebugLog('cover: the plain one not made - ' + Ex.Message);
    end;
    if Length(Options) = 0 then
    begin
      Say('No pictures', 'This book has no pictures to choose from.');
      Exit;
    end;
    if FCoverPick = nil then
      if SteamBigPicture then
        FCoverPick := TCoverPicker.Create(Self, 1.5)
      else
        FCoverPick := TCoverPicker.Create(Self, 1);
    // a Back tile last (zip 524, owner 18:29: "The Cover Of This Book has
    // no Back Option")
    FCoverPick.Show(Format('Cover of %s', [Title]), '', Options, '',
      procedure(const AChoice: string)
      var
        X: TCoverOption;
        Cache: string;
        Again: TEpubBook;
      begin
        Cache := CoverFile(BookFile);
        try
          if AChoice = 'book' then
          begin
            // its own again: the cache made afresh from the book (the open
            // one, or its package read again)
            if FileExists(Cache) then
              System.SysUtils.DeleteFile(Cache);
            if (EpubUnum1.Book <> nil) and SameBook(BookFile, FBookFile) then
              EnsureCover(BookFile, EpubUnum1.Book, Title)
            else
            begin
              BookOpenPath(BookFile);
              try
                Again := TEpubBook.CreateHeader(BookFile);
                try
                  EnsureCover(BookFile, Again, Title);
                finally
                  Again.Free;
                end;
              finally
                BookRelease(BookFile);
              end;
            end;
          end
          else
            for X in Options do
              if X.Choice = AChoice then
              begin
                ForceDirectories(ExtractFilePath(Cache));
                SaveImageCover(X.Data, Cache);
                Break;
              end;
          DebugLog('cover: ' + CoverChoiceText(AChoice) + ' for ' + BookFile);
          // chosen from the library: the library with the new picture
          if LibraryShowing and not FOpening then
            TThread.ForceQueue(nil,
              procedure
              begin
                if LibraryShowing and not FOpening then
                  ShowLibrary;
              end);
        except
          on Ex: Exception do
            Say('Cover not changed', 'The cover was not changed: ' + Ex.Message);
        end;
      end, 'Back');
  finally
    // the package read for this alone
    if Own <> nil then
    begin
      Own.Free;
      BookRelease(BookFile);
    end;
  end;
end;

procedure TfrmMain.miGpuClick(Sender: TObject);
var
  I, P: Integer;
begin
  P := TMenuItem(Sender).Tag;
  if SetGpuPreference(TGpuPreference(P)) then
  begin
    for I := 0 to 2 do
      if miGpu[I] <> nil then
        miGpu[I].IsChecked := I = P;
    DebugLog('graphics preference: ' + TMenuItem(Sender).Text + ' (from the next start)');
    Say('Graphics', 'Windows uses this graphics choice from the next start of EpubReader.');
  end
  else
    Say('Graphics', 'The graphics choice could not be stored (the registry could not be written).');
end;

procedure TfrmMain.FormActivated(Sender: TObject);
begin
  FRedraw.Activated;
end;

procedure TfrmMain.FormDeactivated(Sender: TObject);
begin
  FRedraw.Deactivated;
end;

procedure TfrmMain.RefreshMenu;
begin
  // a menu made in code reaches the window (Windows' / macOS' own menu
  // bar) only when it is recreated
  if (mnuMain <> nil) and (mnuMain.Parent <> nil) then
    mnuMain.RecreateOSMenu;
end;

procedure TfrmMain.BuildRecentMenu;
var
  I: Integer;
  M: TMenuItem;
begin
  while miRecent.ItemsCount > 0 do
    miRecent.Items[0].Free;
  for I := 0 to Min(High(FRecent), RECENT_MAX - 1) do
  begin
    M := TMenuItem.Create(Self);
    M.Parent := miRecent;
    if FRecent[I].Title <> '' then
      M.Text := Format('&%d  %s  (%s)', [(I + 1) mod 10, FRecent[I].Title, BookFileName(FRecent[I].FileName)])
    else
      M.Text := Format('&%d  %s', [(I + 1) mod 10, BookFileName(FRecent[I].FileName)]);
    M.Tag := I;
    M.OnClick := miRecentItemClick;
  end;
  if Length(FRecent) > 0 then
  begin
    M := TMenuItem.Create(Self);
    M.Parent := miRecent;
    M.Text := '-';
    M := TMenuItem.Create(Self);
    M.Parent := miRecent;
    M.Text := 'Clear the list';
    M.OnClick := miClearRecentClick;
  end;
  miRecent.Enabled := Length(FRecent) > 0;
  RefreshMenu;
end;

procedure TfrmMain.BuildNotesMenu;
const
  { Most notes listed (a menu, not an index). }
  MAX_NOTES = 300;
  { Words of a note shown in its item. }
  QUOTE_WORDS = 8;
var
  B: TEpubBook;
  W, K, N, C: Integer;
  Text, Where: string;
  M: TMenuItem;
begin
  while miNotes.ItemsCount > 0 do
    miNotes.Items[0].Free;
  FNoteWords := nil;
  B := EpubUnum1.Book;
  if B <> nil then
  begin
    // a note = a run of words whose role is note, in one document
    W := 0;
    while (W < B.WordCount) and (Length(FNoteWords) < MAX_NOTES) do
    begin
      if B.Words[W].Role <> ewrNote then
      begin
        Inc(W);
        Continue;
      end;
      FNoteWords := FNoteWords + [W];
      Text := '';
      K := W;
      N := 0;
      while (K < B.WordCount) and (B.Words[K].Role = ewrNote) and
        (B.Words[K].Document = B.Words[W].Document) do
      begin
        if N < QUOTE_WORDS then
          Text := Text + ' ' + B.Words[K].Text;
        Inc(N);
        Inc(K);
      end;
      if N > QUOTE_WORDS then
        Text := Text + ' ...';
      // where it is: its chapter
      Where := '';
      C := ChapterOfWord(W);
      if (C >= 0) and (FChapterTitle[C] <> '') then
        Where := FChapterTitle[C] + ': ';
      M := TMenuItem.Create(Self);
      M.Parent := miNotes;
      M.Text := Format('%d. %s%s', [Length(FNoteWords), Where, Trim(Text)]);
      M.Tag := High(FNoteWords);
      M.OnClick := miNoteClick;
      W := K;
    end;
  end;
  miNotes.Enabled := Length(FNoteWords) > 0;
  RefreshMenu;
end;

procedure TfrmMain.miNoteClick(Sender: TObject);
var
  I: Integer;
begin
  I := (Sender as TMenuItem).Tag;
  if (I >= 0) and (I <= High(FNoteWords)) then
    RestoreWord(FNoteWords[I]);
end;

procedure TfrmMain.miRecentItemClick(Sender: TObject);
begin
  OpenRecent((Sender as TMenuItem).Tag);
end;

procedure TfrmMain.OpenRecent(AIndex: Integer);
var
  F: string;
  State: TBookState;
begin
  if (AIndex < 0) or (AIndex > High(FRecent)) then
    Exit;
  // the copy it is read from gone since the library was shown - a USB
  // drive taken out, BookManager closed (owner 21:47: "local storage may
  // be swapped at any time"; zip 399): Android asked again, the folders
  // looked at again, and another copy taken when there is one
  F := FRecent[AIndex].FileName;
  if TouchBuild and IsBookAddress(F) and ((IsStreamName(F) and not StreamReachable(F)) or
    (not IsStreamName(F) and not BookExists(F))) then
  begin
    DebugLog('library: ' + BookFileName(F) + ' is not where it was - the books folders looked at again');
    ListBooksFolders;
    RehomeBooks;
    F := FRecent[AIndex].FileName;
    // a books folder's copy, and none other: its folder read, the book
    // not in it - gone (zip 518); its folder away - said
    if not IsStreamName(F) and not BookExists(F) then
    begin
      if BookOnAwayVolume(F) then
      begin
        SayNotReadable(F, bsAway);
        if LibraryShowing then
          ShowLibrary;
      end
      else
        BookOpenFailed(F, 'No such file');
      Exit;
    end;
  end;
  // one answer (zip 526); the words in SayNotReadable / BookOpenFailed
  State := BookState(F);
  case State of
    // taken off and said in one place (zip 523) - by a copy of its name:
    // BookOpenFailed deletes the entry it is in
    bsGone:
      begin
        DebugLog('open: ' + F + ' - no longer there');
        BookOpenFailed(F, 'No such file');
      end;
    // a file on a card or drive taken out (zip 501): kept, said - a
    // desktop tries it (as before: its open says why)
    bsAway:
      if TouchBuild then
        SayNotReadable(F, bsAway)
      else
        OpenBook(F);
    // a streamed book while its BookManager is away: kept, said (zip 392)
    bsUnreachable:
      SayNotReadable(F, bsUnreachable);
  else
    OpenBook(F);
  end;
end;

procedure TfrmMain.BuildLibrary;
begin
  // over the page, its size: where the text will be
  recLibrary := TRectangle.Create(Self);
  recLibrary.Parent := View1;
  recLibrary.Align := TAlignLayout.Client;
  recLibrary.Stroke.Kind := TBrushKind.None;
  recLibrary.Fill.Kind := TBrushKind.Solid;
  recLibrary.Fill.Color := View1.BackgroundColor;
  recLibrary.HitTest := True;
  recLibrary.Visible := False;
  recLibrary.OnResized := recLibraryResized;
  recLibrary.OnMouseWheel := recLibraryMouseWheel;
  lblLibrary := TLabel.Create(Self);
  lblLibrary.Parent := recLibrary;
  lblLibrary.Align := TAlignLayout.Client;
  lblLibrary.StyledSettings := lblLibrary.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
  lblLibrary.TextSettings.Font.Size := 16;
  lblLibrary.TextSettings.FontColor := View1.TextColor;
  lblLibrary.TextSettings.HorzAlign := TTextAlign.Center;
  lblLibrary.TextSettings.VertAlign := TTextAlign.Center;
  {$IFDEF ANDROID}
  // nothing: an empty library offers BookManager or the phone's own
  // storage in a box like the menu (ShowStartMenu; owner, zip 341)
  lblLibrary.Text := '';
  {$ELSE}
  lblLibrary.Text := 'No books yet: File > Open... (Ctrl+O) to read one.';
  {$ENDIF}
  lblLibrary.HitTest := False;
  tmLibrary := TTimer.Create(Self);
  tmLibrary.Enabled := False;
  tmLibrary.Interval := 1;
  tmLibrary.OnTimer := tmLibraryTimer;
  // what is going on, at the foot
  lblLibNote := TLabel.Create(Self);
  lblLibNote.Parent := recLibrary;
  lblLibNote.Align := TAlignLayout.Bottom;
  lblLibNote.Height := LIB_NOTE_HEIGHT;
  lblLibNote.StyledSettings := lblLibNote.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
  lblLibNote.TextSettings.Font.Size := 14;
  lblLibNote.TextSettings.HorzAlign := TTextAlign.Center;
  lblLibNote.HitTest := False;
  lblLibNote.Visible := False;
  tmScan := TTimer.Create(Self);
  tmScan.Enabled := False;
  tmScan.Interval := SCAN_STEP_MS;
  tmScan.OnTimer := tmScanTimer;
  FStartedAt := TThread.GetTickCount64;
  tmLibLook := TTimer.Create(Self);
  tmLibLook.Interval := LIB_LOOK_MS + 250;
  tmLibLook.OnTimer := tmLibLookTimer;
  // (every platform since zip 569: the spinners end with it)
  tmLibLook.Enabled := True;
  // the library's title at its top (zip 396; its size and words are set
  // in DrawLibrary, a TV's larger) - since zip 644 in Big Picture too (the
  // owner: "When Reader is in a Library you're never quite sure which one
  // it is"); a desktop's window has it in its library bar
  if TouchBuild or MenuLayout then
  begin
    lblLibTitle := TLabel.Create(Self);
    lblLibTitle.Parent := recLibrary;
    lblLibTitle.Align := TAlignLayout.Top;
    lblLibTitle.Height := 40;
    lblLibTitle.Margins.Left := 16;
    lblLibTitle.Margins.Right := 16;
    lblLibTitle.StyledSettings := lblLibTitle.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
      TStyledSetting.Style];
    lblLibTitle.TextSettings.Font.Size := 18;
    lblLibTitle.TextSettings.Font.Style := [TFontStyle.fsBold];
    lblLibTitle.TextSettings.WordWrap := False;
    lblLibTitle.HitTest := False;
    lblLibHint := TLabel.Create(Self);
    lblLibHint.Parent := lblLibTitle;
    lblLibHint.Align := TAlignLayout.Right;
    lblLibHint.Width := 300;
    lblLibHint.StyledSettings := lblLibHint.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
    lblLibHint.TextSettings.Font.Size := 14;
    lblLibHint.TextSettings.HorzAlign := TTextAlign.Trailing;
    lblLibHint.TextSettings.WordWrap := False;
    lblLibHint.HitTest := False;
    lblLibHint.Visible := False;
    // the time at the title's right (zip 647; shown where ClockShown)
    lblLibClock := TLabel.Create(Self);
    lblLibClock.Parent := lblLibTitle;
    lblLibClock.Align := TAlignLayout.Right;
    lblLibClock.Width := 200;
    lblLibClock.StyledSettings := lblLibClock.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
      TStyledSetting.Style];
    lblLibClock.TextSettings.Font.Style := [TFontStyle.fsBold];
    lblLibClock.TextSettings.HorzAlign := TTextAlign.Trailing;
    lblLibClock.TextSettings.WordWrap := False;
    lblLibClock.HitTest := False;
    lblLibClock.Visible := False;
  end;
  // the clock, and the book's name at the page's foot (zip 647)
  tmClock := TTimer.Create(Self);
  tmClock.Interval := 250;
  tmClock.OnTimer := tmClockTimer;
  tmClock.Enabled := True;
  if TouchBuild then
  begin
    // the bar's Menu button, here while the bar is hidden (UpdateControls;
    // a child gets its taps though the title takes none)
    btnLibMenu := AddIconButton(ICON_MENU, '', btnTouchMenuClick);
    btnLibMenu.Parent := lblLibTitle;
    btnLibMenu.Align := TAlignLayout.Right;
    btnLibMenu.Width := TOUCH_BAR_HEIGHT;
    btnLibMenu.Margins.Rect := TRectF.Create(TOUCH_BUTTON_GAP, TOUCH_BUTTON_GAP, 0, TOUCH_BUTTON_GAP);
    btnLibMenu.ShowHint := False;
    btnLibMenu.Visible := False;
    tmLibrary.Interval := TOUCH_OPEN_DELAY;
  end;
  // the covers fill the width and scroll (every platform since zip 559)
  FLibScroll := TVertScrollBox.Create(Self);
  FLibScroll.Parent := recLibrary;
  FLibScroll.Align := TAlignLayout.Client;
  if TouchBuild then
  begin
    // a finger: a drag scrolls, a tap is found under it (the covers take
    // no touches there); a desktop's covers take their own clicks
    FLibScroll.OnMouseDown := LibScrollMouseDown;
    FLibScroll.OnMouseUp := LibScrollMouseUp;
  end
  else
  begin
    // a desktop build: a drag on the box or on a cover scrolls it too
    // (zip 665 - the Steam Deck's screen and a desktop's touch screen
    // give the finger as the mouse)
    FLibScroll.OnMouseDown := LibDragDown;
    FLibScroll.OnMouseMove := LibDragMove;
    FLibScroll.OnMouseUp := LibDragUp;
  end;
end;

{$IF Defined(ANDROID) or Defined(IOS)}
function TfrmMain.AppEvent(AAppEvent: TApplicationEvent; AContext: TObject): Boolean;
begin
  Result := False;
  if AAppEvent = TApplicationEvent.BecameActive then
  begin
    DebugLog('app: in front again');
    // listed again - not when the books were listed a moment ago (zip
    // 535: the start's own BecameActive listed them a second time)
    if LibraryShowing and not tmLibrary.Enabled and not FOpening then
    begin
      if (FLibraryRefreshed <> 0) and (TThread.GetTickCount - FLibraryRefreshed < LIBRARY_FRESH_MS) then
        DebugLog(Format('library: listed %d ms ago - not again', [TThread.GetTickCount - FLibraryRefreshed]))
      else
        ShowLibrary;
    end;
  end
  else if AAppEvent in [TApplicationEvent.WillBecomeInactive, TApplicationEvent.EnteredBackground] then
  begin
    {$IFDEF IOS}
    // iOS makes the app inactive for its own questions too (Allow access
    // to the local network? - 2026-11-28 10:49: the link was stopped by
    // it, so BookManager could no longer hear the iPad): the link ends
    // only when the app really goes to the background
    if AAppEvent = TApplicationEvent.WillBecomeInactive then
    begin
      RememberBook;
      SaveSettings;
      DebugLog('app: not active (a system question, or on its way to the background) - place and settings saved');
      Exit;
    end;
    {$ENDIF}
    // The system ends an app that is not in front without closing it
    // (FormClose never runs): the place in the book and the library are
    // kept whenever the app is left. Zip 323 - until now nothing was
    // kept on a phone at all, so every start read every book again and
    // the library was in the folder's order, not the order read.
    // the book pauses unless Play in the background is On (zip 463: the
    // highlight, the point of it, is not seen out of the app); Play goes
    // on from the word when back
    if FPlaying and not FPlayBackground then
    begin
      StopPlaying;
      DebugLog('app: left - the book paused (Play in the background is Off)');
    end;
    RememberBook;
    SaveSettings;
    DebugLog('app: left - place and settings saved');
    // not in front: Android takes the network away (the announcement
    // failed with Socket Error # 1 while the phone slept, 16:53) - the
    // link ends; Get books from BookManager starts it again
    if LinkRunning then
      StopLink('the app was left');
  end;
end;
{$ENDIF}

function TfrmMain.LibraryShowing: Boolean;
begin
  Result := (recLibrary <> nil) and recLibrary.Visible;
end;

procedure TfrmMain.ShowLibrary;
var
  { The cover chosen before (zip 521): its place and its book. }
  WasSel: Integer;
  WasName: string;
  { A book was open: it is the cover chosen (zip 689). }
  FromBook: Boolean;
begin
  DebugLog('library: showing');
  // the cover chosen (the pad's, a TV's): kept on its book after the
  // library is laid out again - or on the book that comes to its place
  // (zip 521, owner 17:49: after a download the frame stayed where the
  // book had been and the book moved into it looked chosen, but OK held
  // gave the menu of no book)
  WasSel := -1;
  WasName := '';
  if LibraryShowing and (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
  begin
    WasSel := FCoverSel;
    if (FCoverImages[FCoverSel].Tag >= 0) and (FCoverImages[FCoverSel].Tag <= High(FRecent)) then
      WasName := BookFileName(FRecent[FCoverImages[FCoverSel].Tag].FileName);
  end;
  // the book stops (paused: Play resumes it once back on the page), and the
  // contents panel, which means nothing here, goes (owner)
  StopPlaying;
  lbToc.Visible := False;
  Splitter1.Visible := False;
  // the open book first, with where it is - and its cover the one chosen
  // (zip 689: "the book you were just reading should be highlighted")
  FromBook := not LibraryShowing and (EpubUnum1.Book <> nil) and (FBookFile <> '');
  RememberBook;
  if FromBook then
  begin
    WasSel := 0;
    WasName := BookFileName(FBookFile);
  end;
  // ...and CLOSED (zip 687 - the owner 2026-12-05 14:37: "That isn't the
  // open book - it's the last one I was reading / It should not be open
  // when on the library screen"): its file is free (moved, removed, its
  // copy dropped, read from its download at once); its cover opens it
  // again at its place. Until 687 it stayed open behind the library, and
  // every "not the open book" rule held for it
  CloseOpenBook;
  RefreshBooks;
  DrawLibrary(WasSel, WasName, FromBook);
end;

procedure TfrmMain.CloseOpenBook;
begin
  if EpubUnum1.Book = nil then
    Exit;
  DebugLog('library: ' + ExtractFileName(FBookFile) + ' closed - its place kept');
  StopPlaying;
  EpubUnum1.Active := False;
  View1.Clear;
  FBookFile := '';
  FAudioPath := '';
  FClip := -1;
end;

procedure TfrmMain.RefreshBooks;
begin
  FLibraryRefreshed := TThread.GetTickCount;
  DropDoubleBooks;
  if TouchBuild then
  begin
    ListBooksFolders;
    // a book in two places (a books folder and BookManager): read from the
    // one there now, the device's own first (zip 399)
    RehomeBooks;
    DropMissingBooks;
  end
  else
  begin
    // a desktop (zip 484): no BookManager stream - the web library shown
    // asked again for its list (every WEB_LOOK_MS until it answers; a
    // phone's stream look does it), and its books listed (its only books
    // folder) for ScanTranscribed to take in
    WebLook(False);
    ListBooksFolders;
    // the files are looked for (zip 563, owner 05:51: "Verify downloaded
    // books are still there"): one gone is read from the library that
    // lists it, else taken off - until 563 a desktop kept it, faint
    DropMissingBooks;
  end;
  // EpubBuilder's books not seen before: into the library
  ScanTranscribed;
  // in the chosen order (the book read last first); the covers' Tag is
  // still the index in FRecent
  if FLibrarySort <> lsRecent then
    EnsureLibraryMeta;
end;

procedure TfrmMain.RedrawLibrary;
var
  WasSel: Integer;
  WasName: string;
begin
  DebugLog('library: drawn again (nothing listed anew)');
  WasSel := -1;
  WasName := '';
  if LibraryShowing and (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
  begin
    WasSel := FCoverSel;
    if (FCoverImages[FCoverSel].Tag >= 0) and (FCoverImages[FCoverSel].Tag <= High(FRecent)) then
      WasName := BookFileName(FRecent[FCoverImages[FCoverSel].Tag].FileName);
  end;
  if FLibrarySort <> lsRecent then
    EnsureLibraryMeta;
  DrawLibrary(WasSel, WasName);
end;

procedure TfrmMain.DrawLibrary(AWasSel: Integer; const AWasName: string; AFromBook: Boolean);
var
  { The cover to choose (zip 689) and its book's file name. }
  SelAt: Integer;
  SelName, Lib: string;
  I, K: Integer;
  Img: TImage;
  F: string;
  Tick: Cardinal;
  Order: TArray<Integer>;
  Here, Away, Checking: Integer;
  { The books left out as unavailable (FHideUnavailable; zip 583). }
  Hidden: Integer;
  State: TBookState;
  AwayNames: string;
  {$IF Defined(ANDROID) or Defined(IOS)}
  OwnF: string;
  {$ENDIF}
  OwnList: TArray<string>;
  { another edition of a book shown already: left out (zip 643) }
  Editions: TArray<Boolean>;
  {$IF not (Defined(ANDROID) or Defined(IOS))}
  { (zip 488: why the library is empty, on a desktop) }
  Listed: Integer;
  Shown, Empty, Where, HeardName: string;
  Peer: TLinkPeer;
  { (zip 690: a paired BookManager of link 1, or one that did not prove
    the pairing) }
  OldName, UncheckedName, Proof: string;
  {$ENDIF}
begin
  AwayNames := '';
  for I := 0 to High(FCoverImages) do
    FCoverImages[I].Free;
  FCoverImages := nil;
  // in the chosen order (the book read last first); the covers' Tag is
  // still the index in FRecent (the details an order needs: RefreshBooks)
  Order := LibraryOrder;
  Here := 0;
  Away := 0;
  Checking := 0;
  Hidden := 0;
  // Android (zip 481) and iOS (zip 482, owner 05:04 "This definition also
  // needs applying to ios"): the reader's own Books folder holds the copies
  // BookManager sent (the link panel, an offer) and Download book's - on
  // iOS Documents/EpubUnum/Books
  // all of them since zip 501 (a memory card's, a USB drive's - Download
  // to)
  OwnList := nil;
  {$IF Defined(ANDROID) or Defined(IOS)}
  for OwnF in OwnBooksFolders do
    if OwnF <> '' then
      OwnList := OwnList + [IncludeTrailingPathDelimiter(ExpandFileName(OwnF))];
  {$ENDIF}
  // one cover per book across editions too (zip 643): the same title by
  // the same author from two BookManagers, each its own file - the best
  // copy shown (EditionsShown)
  Editions := EditionsShown(Order);
  for K := 0 to High(Order) do
  begin
    I := Order[K];
    // a library's books that is not the one shown (zip 471: Select
    // library) - the device's own are always shown
    if LibraryHides(FRecent[I].FileName) then
      Continue;
    // another copy of a book whose best copy is shown (zip 643) - in no
    // count (zip 646: before the line below, a faint copy left out was
    // counted "unavailable, not shown" though its book was there)
    if (I <= High(Editions)) and not Editions[I] then
      Continue;
    // one that cannot be read now, and the menu's Show unavailable books
    // is Off (zip 583)
    if UnavailableHidden(FRecent[I].FileName) then
    begin
      Inc(Hidden);
      Continue;
    end;
    Tick := TThread.GetTickCount;
    EnsureCover(FRecent[I].FileName, nil, FRecent[I].Title);
    // one cover held the window for four seconds at two starts
    // (2026-11-26, a different book each time): which part, next time
    if TThread.GetTickCount - Tick > SLOW_COVER_MS then
      DebugLog(Format('library: SLOW - making sure of that cover took %d ms', [TThread.GetTickCount - Tick]));
    Img := TImage.Create(Self);
    if FLibScroll <> nil then
      Img.Parent := FLibScroll
    else
      Img.Parent := recLibrary;
    Img.WrapMode := TImageWrapMode.Fit;
    // in the touch library the box under the covers takes the finger: a
    // drag scrolls, a tap is found there (LibScrollMouseUp); a desktop's
    // cover takes its click and shows its hint
    Img.HitTest := not TouchBuild;
    Img.Cursor := crHandPoint;
    Img.Tag := I;
    Img.Hint := FRecent[I].Title;
    if Img.Hint = '' then
      Img.Hint := BookFileName(FRecent[I].FileName);
    // what the orders go by (a desktop shows it over the cover)
    if FRecent[I].Author <> '' then
      Img.Hint := Img.Hint + ' - ' + FRecent[I].Author;
    if FRecent[I].Year > 0 then
      Img.Hint := Img.Hint + Format(' (%d)', [FRecent[I].Year]);
    if FRecent[I].Genre <> '' then
      Img.Hint := Img.Hint + ' - ' + FRecent[I].Genre;
    // never in Big Picture or on the Steam Deck (zip 664, the owner
    // 2026-12-05 11:18 of the Deck: "it's showing ToolTips - these do not
    // go away, better if they never showed in the first place"): a
    // windowed desktop's mouse only (a touch build's cover takes no mouse
    // - HitTest above). ShowHint False alone was NOT enough (664 on the
    // Deck, 12:14: the tooltip still there, over the About box too):
    // there is no hint text at all
    if TouchBuild or SteamBigPicture or SteamOnDeck then
      Img.Hint := '';
    Img.ShowHint := Img.Hint <> '';
    Img.OnClick := CoverClick;
    // a drag that begins on a cover scrolls the library (zip 665)
    if not TouchBuild then
    begin
      Img.OnMouseDown := LibDragDown;
      Img.OnMouseMove := LibDragMove;
      Img.OnMouseUp := LibDragUp;
    end;
    F := CoverFile(FRecent[I].FileName);
    Tick := TThread.GetTickCount;
    if FileExists(F) then
      try
        Img.Bitmap.LoadFromFile(F);
      except
        // a damaged cache file: made again next time
        System.SysUtils.DeleteFile(F);
      end;
    if TThread.GetTickCount - Tick > SLOW_COVER_MS then
      DebugLog(Format('library: SLOW - loading that cover''s picture took %d ms (%s)', [TThread.GetTickCount - Tick,
        F]));
    // a book no longer there: faint (a click takes it off the list); a
    // streamed one while its BookManager is away too (zip 392)
    State := BookState(FRecent[I].FileName);
    // at a start, not sure yet (zip 569): its BookManager or web library
    // has not answered so far, or its file is gone and a paired
    // BookManager not heard yet may list it - a spinner for LIB_LOOK_MS,
    // not "Unavailable" (21 covers said so for 0.8 s before the Pi was
    // heard). A card or drive that is out IS known: unavailable at once
    if (State in [bsUnreachable, bsGone]) and (TThread.GetTickCount64 - FStartedAt < LIB_LOOK_MS) then
    begin
      MarkChecking(Img);
      Inc(Checking);
    end
    else if State <> bsHere then
    begin
      // faded was not enough to see on the TV (owner 2026-11-27 21:59: "2
      // books are unavailable but none are a different colour indicating
      // unavailable"; zip 401): a dark shade over the cover and the word
      MarkUnavailable(Img);
      Inc(Away);
      AwayNames := AwayNames + ', ' + ChangeFileExt(BookFileName(FRecent[I].FileName), '');
    end
    else
      Inc(Here);
    // A LOCAL COPY = DOWNLOADED (owner 2026-11-30 04:59: "If a book has a
    // local copy it is deemed downloaded"): a book downloaded here from
    // BookManager or a web library (zip 475: the device's own file now,
    // where it came from kept in TRecentBook.Stream), and on Android / iOS
    // (zips 481 - 482) a book in the reader's own Books folder (sent by
    // BookManager through the link panel, or put there over USB / with the
    // Files app). A book of a folder the user chose, or elsewhere in the
    // iPad's Documents, is the device's own - not marked. A streamed book
    // with a copy in the cache is NOT (zip 483, owner 05:13: it stays in
    // its library - the system may empty the cache).
    // And in BookManager's or a web library's view every book read from a
    // copy here (zip 561: they are shown there now).
    if not IsStreamName(FRecent[I].FileName) and ((FRecent[I].Stream <> '') or
      not SameText(ShownLibrary, LIBRARY_DOWNLOADED) or
      (not IsBookAddress(FRecent[I].FileName) and InOwnFolder(FRecent[I].FileName, OwnList))) then
      MarkDownloaded(Img)
    // a streamed book kept whole in the cache (zip 586, the owner's
    // screenshot with the Pi off: three cached books readable and not
    // marked, "like Ender's Shadow is") - in every library
    else if IsStreamName(FRecent[I].FileName) and StreamHasCopy(FRecent[I].FileName) then
      MarkDownloaded(Img, 'Cached');
    FCoverImages := FCoverImages + [Img];
  end;
  // which ones, when that changes
  if AwayNames <> FAwayWas then
  begin
    FAwayWas := AwayNames;
    if AwayNames <> '' then
      DebugLog(Format('library: %d unavailable - %s', [Away, Copy(AwayNames, 3, MaxInt)]));
  end;
  // the title: how many can be read now, how many not (zip 396)
  if lblLibTitle <> nil then
  begin
    // its name first on an iPhone / iPad (zip 471: "Public - 2 books
    // available"), on Android (zip 480) and the desktops (zip 484)
    lblLibTitle.Text := LibraryTitle(LibraryName(ShownLibrary), Here, Away);
    if Hidden > 0 then
      lblLibTitle.Text := lblLibTitle.Text + Format(' (%d unavailable, not shown)', [Hidden]);
    if Checking > 0 then
      lblLibTitle.Text := lblLibTitle.Text + Format(' - checking %d...', [Checking]);
    lblLibTitle.TextSettings.FontColor := View1.TextColor;
    lblLibHint.TextSettings.FontColor := View1.TextColor;
    if FTV then
    begin
      lblLibTitle.Height := 64;
      lblLibTitle.TextSettings.Font.Size := 28;
      lblLibHint.TextSettings.Font.Size := 20;
      lblLibHint.Text := 'Hold OK for the menu';
      lblLibHint.Visible := True;
    end
    // Big Picture (zip 644): read from across a room too, as a TV's
    else if not TouchBuild then
    begin
      lblLibTitle.Height := 64;
      lblLibTitle.TextSettings.Font.Size := 28;
    end;
    // in EVERY layout, empty too (ui-design 3.7 - zip 680: Big Picture's
    // empty Downloaded had no title and no clock, 2026-12-05 14:07)
    lblLibTitle.Visible := True;
  end;
  // a desktop's library bar (zip 562): the same words, and the order
  if lblLibBarTitle <> nil then
  begin
    lblLibBarTitle.Text := LibraryTitle(LibraryName(ShownLibrary), Here, Away);
    if Hidden > 0 then
      lblLibBarTitle.Text := lblLibBarTitle.Text + Format(' (%d unavailable, not shown)', [Hidden]);
    if Checking > 0 then
      lblLibBarTitle.Text := lblLibBarTitle.Text + Format(' - checking %d...', [Checking]);
    if cbLibSort.ItemIndex <> Ord(FLibrarySort) then
      cbLibSort.ItemIndex := Ord(FLibrarySort);
  end;
  FLibChecking := Checking;
  if Checking > 0 then
    DebugLog(Format('library: %d book(s) not sure yet (a spinner) - known within %d ms of the start', [Checking,
      LIB_LOOK_MS]));
  lblLibrary.Visible := (Here + Away + Checking = 0) and (Length(FScanQueue) = 0) and not FScanReading;
  // left with an empty library: Private when a paired BookManager is here,
  // else Public (zip 680 - the owner 2026-12-05 14:07, Downloaded empty in
  // Big Picture: "If you are left with an empty library you should switch
  // to private if available or public if no private")
  if lblLibrary.Visible and (Hidden = 0) and EmptyLibraryMove then
    lblLibrary.Visible := False;
  {$IF not (Defined(ANDROID) or Defined(IOS))}
  // why it is empty (zip 488 - a desktop paired with the BookManager on
  // the same computer showed "No books yet": its 12 books were the
  // computer's own files, so in Downloaded - one entry per file name, the
  // device's copy first)
  if lblLibrary.Visible then
  begin
    Shown := ShownLibrary;
    Listed := LibraryListedCount(Shown);
    // where Select library is: Big Picture has no menu bar (zip 560 - it
    // said "File > Select library..." there)
    if MenuLayout then
      Where := 'the menu''s Select library'
    else
      Where := 'File > Select library...';
    // a BookManager on the network (paired or not)
    HeardName := '';
    OldName := '';
    UncheckedName := '';
    if FStreams <> nil then
      for Peer in FStreams.Finder.Peers do
        if Peer.App = LINK_APP_MANAGER then
        begin
          if HeardName = '' then
            HeardName := LinkPeerShown(Peer);
          Proof := FStreams.ProofNote(Peer.Id);
          if (Proof = 'needs updating') and (OldName = '') then
            OldName := LinkPeerShown(Peer)
          else if (Proof = 'could not be checked') and (UncheckedName = '') then
            UncheckedName := LinkPeerShown(Peer);
        end;
    if Hidden > 0 then
      // every book it has is left out (zip 583)
      Empty := Format('None of %s''s %d book(s) can be read now, and unavailable books are not shown (the ' +
        'menu''s Show unavailable books).', [LibraryName(Shown), Hidden])
    else if Shown = LIBRARY_CACHED then
      Empty := Format('Nothing cached: a streamed book is kept here once it has been read, while there is ' +
        'room (%s for the other libraries).', [Where])
    else if (Shown = LIBRARY_DOWNLOADED) and MenuLayout then
      // (its "Open a book" left the menu in zip 582)
      Empty := 'No books yet: the menu''s Select library for Private (your own server) or Public.'
    else if Shown = LIBRARY_DOWNLOADED then
      Empty := 'No books yet: File > Open... (Ctrl+O) to read one, or File > Select library... for Private ' +
        '(your own server) or Public.'
    else if Listed > 0 then
      Empty := Format('All %d of %s''s books are on this %s already - they are in Downloaded (%s).', [Listed,
        LibraryName(Shown), DeviceWord, Where])
    else if (Shown = LIBRARY_BOOKMANAGER) and (OldName <> '') and not BookManagerUp then
      // paired, of link 1 (zip 690, Link-protocol 12d): nothing is sent to it
      Empty := Format('No books from BookManager yet: %s needs updating - it cannot prove that it is the ' +
        'BookManager this %s paired with, so nothing is sent to it.', [OldName, DeviceWord])
    else if (Shown = LIBRARY_BOOKMANAGER) and (UncheckedName <> '') and not BookManagerUp then
      Empty := Format('No books from BookManager yet: %s could not be checked - it did not prove that it is ' +
        'the BookManager this %s paired with, so nothing is sent to it.', [UncheckedName, DeviceWord])
    else if (Shown = LIBRARY_BOOKMANAGER) and (HeardName <> '') and not BookManagerUp then
      // heard, not paired (zip 560: "start it on your computer" with
      // "BookManager on pi5" heard all the while)
      Empty := Format('No books from BookManager yet: %s is on this network, but this %s is not paired with ' +
        'it - %s > BookManager, then choose this %s in BookManager (or its admin program).', [HeardName,
        DeviceWord, Where, DeviceWord])
    else if (Shown = LIBRARY_BOOKMANAGER) and (HeardName <> '') then
      Empty := Format('No books from %s yet - its list has not come, or it has no books.', [HeardName])
    else if (Shown = LIBRARY_BOOKMANAGER) and (TThread.GetTickCount64 - FStartedAt < LIB_LOOK_MS) then
      Empty := 'Looking for BookManager on this network...'
    else if Shown = LIBRARY_BOOKMANAGER then
      Empty := Format('No books from BookManager yet: none is heard on this network - start it on your ' +
        'computer (%s > BookManager pairs this %s with it).', [Where, DeviceWord])
    else
      Empty := Format('No books from the %s library yet - its list has not come (is the internet there?).',
        [LibraryName(Shown)]);
    if lblLibrary.Text <> Empty then
    begin
      lblLibrary.Text := Empty;
      DebugLog('library: empty - ' + Empty);
    end;
  end;
  {$ENDIF}
  recLibrary.Fill.Color := View1.BackgroundColor;
  lblLibrary.TextSettings.FontColor := View1.TextColor;
  lblLibNote.TextSettings.FontColor := View1.TextColor;
  // (the line stays while books are being copied in: it says how far)
  if (Length(FScanQueue) = 0) and not FScanReading then
    LibraryNote('');
  recLibrary.Visible := True;
  recLibrary.BringToFront;
  // the pad's choice: none until the pad moves it - and its frame hidden
  // (zip 520: it stayed where the last book removed had been, an empty
  // square behind the empty library's box)
  FCoverSel := -1;
  if recCoverSel <> nil then
    recCoverSel.Visible := False;
  LayoutLibrary;
  // the choice back (zip 521): its book where it is now, else the book in
  // its place (the last when the library is shorter); none on an empty one.
  // ALWAYS ONE when there are books (zip 689 - the owner 2026-12-05 14:43:
  // "When you have finished reading a book the book you were just reading
  // should be highlighted in the Library / When switching Library always
  // make the first item in it the active one / The only time you should
  // see the no book selected library menu is when there are no books"):
  // the book just read; in a library other than the one drawn last, the
  // first; else as before; nothing chosen yet - the first
  SelAt := AWasSel;
  SelName := AWasName;
  Lib := ShownLibrary;
  if not SameText(Lib, FDrawnLibrary) and not AFromBook then
  begin
    if FDrawnLibrary <> '' then
      DebugLog('library: ' + LibraryName(Lib) + ' shown - its first book chosen');
    SelAt := 0;
    SelName := '';
  end;
  FDrawnLibrary := Lib;
  if SelAt < 0 then
    SelAt := 0;
  if Length(FCoverImages) > 0 then
  begin
    FCoverSel := Min(SelAt, High(FCoverImages));
    if SelName <> '' then
      for I := 0 to High(FCoverImages) do
        if (FCoverImages[I].Tag >= 0) and (FCoverImages[I].Tag <= High(FRecent)) and
          SameText(BookFileName(FRecent[FCoverImages[I].Tag].FileName), SelName) then
        begin
          FCoverSel := I;
          Break;
        end;
    if AFromBook then
      DebugLog('library: the book just read chosen - cover ' + IntToStr(FCoverSel));
    ShowCoverSelection;
  end;
  UpdateControls;
  // a phone with no books: where they come from (not while books are
  // being read or copied in, nor over a menu already showing)
  OfferBooksIfEmpty;
  // new books being read in: "Adding books" over it (zip 411)
  ScanFrame;
end;

procedure TfrmMain.OfferBooksIfEmpty;
begin
  // (the books shown: a library not shown has its own - zip 471)
  if TouchBuild and LibraryShowing and (ShownBookCount = 0) and (Length(FScanQueue) = 0) and
    not FScanReading and
    (FPadMenu <> nil) and not FPadMenu.Showing then
    ShowStartMenu;
end;

procedure TfrmMain.DropMissingBooks;
var
  I, J, N, Homed: Integer;
  F, Twin: string;
  Other: Boolean;
begin
  N := 0;
  Homed := 0;
  for I := High(FRecent) downto 0 do
    if BookState(FRecent[I].FileName) = bsGone then
    begin
      F := FRecent[I].FileName;
      // a desktop (zip 563): a file whose FOLDER cannot be reached - a
      // drive unplugged, a share away - is kept, faint, as before; only a
      // file gone from a folder that is there is gone
      if not TouchBuild and not IsBookAddress(F) and not TDirectory.Exists(ExtractFileDir(F)) then
        Continue;
      // the copy here is gone and a library lists the book (zip 563 - the
      // owner took his copies away and BookManager's view was 23 covers
      // "Downloaded" and "Unavailable"): read from that library from now
      // on, its place kept. Not the open book (closed below, as before)
      Twin := '';
      if not IsBookAddress(F) and not ((FBookFile <> '') and SameFileName(FBookFile, F)) then
        Twin := StreamTwinOf(F);
      if Twin <> '' then
      begin
        Other := False;
        for J := 0 to High(FRecent) do
          if (J <> I) and SameText(FRecent[J].FileName, Twin) then
            Other := True;
        if not Other then
        begin
          DebugLog('library: ' + F + ' is gone - read from ' + StreamFolderName(Twin) + ' from now on (' + Twin +
            ')');
          FRecent[I].FileName := Twin;
          FRecent[I].Stream := '';
          Inc(Homed);
          Continue;
        end;
      end;
      // a start: a paired BookManager not heard yet may list it (the Pi
      // was heard 0.1 s after the first drawing) - kept until one is on
      // the network or LIB_LOOK_MS is over, so its place is not lost
      if not IsBookAddress(F) and (FLinkTokens <> '') and not BookManagerUp and
        (TThread.GetTickCount64 - FStartedAt < LIB_LOOK_MS) then
        Continue;
      DebugLog('library: ' + FRecent[I].FileName + ' is gone - taken off');
      // the open book itself: closed (its file is no more)
      if (FBookFile <> '') and SameFileName(FBookFile, FRecent[I].FileName) then
      begin
        StopPlaying;
        EpubUnum1.Active := False;
        View1.Clear;
        FBookFile := '';
      end;
      Delete(FRecent, I, 1);
      Inc(N);
    end;
  if N + Homed = 0 then
    Exit;
  BuildRecentMenu;
  SaveSettings;
end;

procedure TfrmMain.HideLibrary;
var
  I: Integer;
begin
  if not LibraryShowing then
    Exit;
  recLibrary.Visible := False;
  for I := 0 to High(FCoverImages) do
    FCoverImages[I].Free;
  FCoverImages := nil;
  FCoverSel := -1;
  if recCoverSel <> nil then
    recCoverSel.Visible := False;
  // the contents panel back, left of the page as before (not in Big
  // Picture or on a phone: the menu has the contents)
  if not MenuLayout then
  begin
    lbToc.Visible := True;
    Splitter1.Visible := True;
    Splitter1.Position.X := lbToc.Position.X + lbToc.Width;
  end;
  UpdateControls;
  // no "Adding books" over a page: the books join the library unseen
  ScanFrame;
end;

procedure TfrmMain.LayoutLibrary;
var
  N, Cols, K, Row, Col, Free2: Integer;
  AreaW, AreaH, W, BestW, X0, Y0, TileH: Single;
  { The user's own number of columns is in force (FLibColumns). }
  Own: Boolean;
begin
  // (a desktop's line is below, with what it came to)
  if TouchBuild then
    DebugLog('library: layout');
  N := Length(FCoverImages);
  if (N = 0) or not LibraryShowing then
    Exit;
  AreaW := recLibrary.Width;
  AreaH := recLibrary.Height;
  if lblLibNote.Visible then
    AreaH := AreaH - LIB_NOTE_HEIGHT;
  if TouchBuild then
    // A phone or tablet (zip 323; owner: "needs to adapt to screen
    // width"): the columns come from the width, the rows scroll.
    Cols := Max(LIB_COLS_MIN, Trunc(AreaW / TOUCH_COVER_WIDTH))
  else
  begin
    // A desktop (zip 559): LIB_COLS_BASE columns in a library of 16 : 9,
    // more in a wider one, fewer in a narrower; the rows scroll. Until
    // 559 every cover was on the one screen, as small as that needed.
    AreaW := AreaW - LIB_SCROLL_BAR;
    if (AreaW <= 1) or (AreaH <= 1) then
      Exit;
    Cols := Max(LIB_COLS_MIN, Round(LIB_COLS_BASE * (AreaW / AreaH) / LIB_COLS_ASPECT));
    // ... and none narrower than LIB_COL_MIN_WIDTH: a small screen or
    // window has fewer (zip 594)
    Cols := Max(LIB_COLS_MIN, Min(Cols, Trunc(AreaW / LIB_COL_MIN_WIDTH)));
  end;
  // the user's own number (Settings' Columns, zip 595 - the owner, of the
  // Steam Deck: "This is why we need user-adjustable columns"): that many,
  // whatever the screen; the rows scroll, so nothing is lost
  Own := (FLibColumns >= LIB_COLS_MIN) and (FLibColumns <= LIB_COLS_MAX);
  if Own then
    Cols := FLibColumns;
  // The large cover is never taller than the window, so on a screen held
  // sideways the covers are smaller and more of them go across. (Not
  // with the user's own number: it is kept.)
  W := (AreaW - (Cols + 1) * COVER_GAP) / Cols;
  BestW := ((AreaH - 3 * COVER_GAP) / 2) / COVER_ASPECT;
  if not Own and (BestW > 1) and (W > BestW) then
  begin
    W := BestW;
    Cols := Max(LIB_COLS_MIN, Trunc((AreaW - COVER_GAP) / (W + COVER_GAP)));
  end;
  if W <= 1 then
    Exit;
  TileH := W * COVER_ASPECT;
  X0 := (AreaW - (Cols * W + (Cols - 1) * COVER_GAP)) / 2;
  Y0 := COVER_GAP;
  if not TouchBuild then
    DebugLog(Format('library: layout - %d covers in %d columns, each %.0f x %.0f, the library %.0f x %.0f', [N, Cols,
      W, TileH, AreaW, AreaH]));
  // every cover one tile (Settings' Current book larger: Off; zip 595)
  if FLibPlain then
  begin
    for K := 0 to N - 1 do
      FCoverImages[K].SetBounds(X0 + (K mod Cols) * (W + COVER_GAP), Y0 + (K div Cols) * (TileH + COVER_GAP), W,
        TileH);
    if FCoverSel >= 0 then
      ShowCoverSelection;
    Exit;
  end;
  // the current book: 2 x 2 tiles
  FCoverImages[0].SetBounds(X0, Y0, 2 * W + COVER_GAP, 2 * TileH + COVER_GAP);
  // the others: beside it in the first two rows, then full rows
  Free2 := 2 * (Cols - 2);
  for K := 0 to N - 2 do
  begin
    if K < Free2 then
    begin
      Row := K div (Cols - 2);
      Col := 2 + K mod (Cols - 2);
    end
    else
    begin
      Row := 2 + (K - Free2) div Cols;
      Col := (K - Free2) mod Cols;
    end;
    FCoverImages[K + 1].SetBounds(X0 + Col * (W + COVER_GAP), Y0 + Row * (TileH + COVER_GAP), W, TileH);
  end;
  // the pad's frame follows its cover
  if FCoverSel >= 0 then
    ShowCoverSelection;
end;

procedure TfrmMain.recLibraryResized(Sender: TObject);
begin
  LayoutLibrary;
end;

procedure TfrmMain.recLibraryMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
  var Handled: Boolean);
begin
  PointerUsed;
  Handled := True;
end;

procedure TfrmMain.CoverClick(Sender: TObject);
var
  I: Integer;
begin
  // only the mouse comes here (the pad's choice is PadPress's own)
  PointerUsed;
  // the end of a drag that scrolled the library opens nothing (zip 665)
  if FLibDragged then
  begin
    FLibDragged := False;
    Exit;
  end;
  I := (Sender as TImage).Tag;
  CoverChosen(I);
end;

procedure TfrmMain.PointerUsed;
begin
  // a touch build's finger is no control method to name keys for
  if not TouchBuild then
    SetPadKeys(True);
end;

procedure TfrmMain.PadMenuPointer(Sender: TObject);
begin
  PointerUsed;
end;

procedure TfrmMain.CoverChosen(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FRecent)) or tmLibrary.Enabled or FOpening then
    Exit;
  // a tap meant for the menu box (a second tap on Done, as it closed)
  // opens nothing: the box shows, or closed a moment ago (owner 18:40:
  // "It opened a book - don't know which one")
  if (FPadMenu <> nil) and (FPadMenu.Showing or (TThread.GetTickCount64 - FPadMenu.HiddenAt < 700)) then
  begin
    DebugLog('library: a tap just after the menu closed - no book opened');
    Exit;
  end;
  OpenCover(AIndex);
end;

procedure TfrmMain.OpenCover(AIndex: Integer);
var
  I: Integer;
  Name, Opened: string;
begin
  I := AIndex;
  if (I < 0) or (I > High(FRecent)) or tmLibrary.Enabled or FOpening then
    Exit;
  // the open book: back to it, where it was
  if (EpubUnum1.Book <> nil) and (FBookFile <> '') and
    ((IsBookAddress(FRecent[I].FileName) and SameText(FRecent[I].FileName, FBookFile)) or
    (not IsBookAddress(FRecent[I].FileName) and SameFileName(ExpandFileName(FRecent[I].FileName), FBookFile))) then
  begin
    HideLibrary;
    // it plays as a book just opened does (zip 461 - the owner, 20:21:
    // "Menu -> Library + open same book - no autostart")
    Opened := FBookFile;
    TThread.ForceQueue(nil,
      procedure
      begin
        AutoPlay(Opened);
      end);
    Exit;
  end;
  // opened from a timer: the click must not free its own image (the book
  // opening ends in HideLibrary)
  FLibraryOpen := I;
  if TouchBuild then
  begin
    // Reading a book takes seconds in which nothing moves (owner,
    // 2026-11-25: "this also needs disguising"): the other covers fade
    // and the foot says what is being done; the timer leaves the window
    // time to be drawn so before the book is read.
    for I := 0 to High(FCoverImages) do
      if FCoverImages[I].Tag <> AIndex then
        FCoverImages[I].Opacity := 0.25;
    Name := FRecent[AIndex].Title;
    if Name = '' then
      Name := ChangeFileExt(BookFileName(FRecent[AIndex].FileName), '');
    LibraryNote('Opening ' + Name + ' ...');
  end;
  tmLibrary.Enabled := True;
end;

procedure TfrmMain.tmLibraryTimer(Sender: TObject);
begin
  tmLibrary.Enabled := False;
  OpenRecent(FLibraryOpen);
  // not opened and not being opened (the library still shows): as it was
  // - drawn again, nothing listed anew (zip 535)
  if TouchBuild and LibraryShowing and not FOpening then
    RedrawLibrary;
end;

procedure TfrmMain.LibraryNote(const AText: string);
var
  Was: Boolean;
begin
  if lblLibNote = nil then
    Exit;
  Was := lblLibNote.Visible;
  lblLibNote.Text := AText;
  lblLibNote.Visible := AText <> '';
  if lblLibNote.Visible then
    lblLibNote.BringToFront;
  // the covers keep clear of the line
  if (Was <> lblLibNote.Visible) and (FLibScroll = nil) then
    LayoutLibrary;
end;

procedure TfrmMain.LibScrollMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  FTapAt := PointF(X, Y);
  FTapTick := TThread.GetTickCount64;
end;

procedure TfrmMain.LibScrollMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
var
  I: Integer;
  P: TPointF;
begin
  if (Abs(X - FTapAt.X) > TAP_SLOP) or (Abs(Y - FTapAt.Y) > TAP_SLOP) then
    Exit;
  // the covers' places are the scrolled content's
  P := PointF(X + FLibScroll.ViewportPosition.X, Y + FLibScroll.ViewportPosition.Y);
  for I := 0 to High(FCoverImages) do
    if FCoverImages[I].BoundsRect.Contains(P) then
    begin
      // a tap: opened; held: selected and its menu (zip 476 - it was the
      // other way round since zip 445)
      if TThread.GetTickCount64 - FTapTick >= LONG_PRESS_MS then
        CoverMenu(I)
      else
        CoverChosen(FCoverImages[I].Tag);
      Exit;
    end;
end;

procedure TfrmMain.LibDragDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  PointerUsed;
  FLibDragged := False;
  FLibDragDown := (Button = TMouseButton.mbLeft) and (FLibScroll <> nil) and (Sender is TControl);
  if not FLibDragDown then
    Exit;
  // the form's units: a cover moves with the scroll, the form does not
  FLibDragFrom := TControl(Sender).LocalToAbsolute(PointF(X, Y)).Y;
  FLibDragTop := FLibScroll.ViewportPosition.Y;
end;

procedure TfrmMain.LibDragMove(Sender: TObject; Shift: TShiftState; X, Y: Single);
var
  At, Top, Most, Bottom: Single;
  I: Integer;
begin
  if not FLibDragDown or (FLibScroll = nil) or not (Sender is TControl) then
    Exit;
  At := TControl(Sender).LocalToAbsolute(PointF(X, Y)).Y;
  // a tap's own wobble is no drag
  if not FLibDragged and (Abs(At - FLibDragFrom) <= TAP_SLOP) then
    Exit;
  FLibDragged := True;
  // no further than the last row and its gap (the covers' places are the
  // scrolled content's, as in LibScrollMouseUp)
  Bottom := 0;
  for I := 0 to High(FCoverImages) do
    Bottom := Max(Bottom, FCoverImages[I].BoundsRect.Bottom);
  Most := Max(Single(0), Bottom + COVER_GAP - FLibScroll.Height);
  // the covers follow the finger: drawn up, they go up
  Top := Max(Single(0), Min(Most, FLibDragTop - (At - FLibDragFrom)));
  if not SameValue(Top, FLibScroll.ViewportPosition.Y, 0.5) then
    FLibScroll.ViewportPosition := PointF(FLibScroll.ViewportPosition.X, Top);
end;

procedure TfrmMain.LibDragUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Single);
begin
  // FLibDragged stays until the next press: the click that may follow
  // this (a cover's) reads it
  if FLibDragDown and FLibDragged then
    DebugLog(Format('library: dragged - the covers scrolled to %.0f', [FLibScroll.ViewportPosition.Y]));
  FLibDragDown := False;
end;

function TfrmMain.StoreIndexesValue: string;
begin
  // the size chosen, and what is kept now (zip 397)
  if FStoreUsed >= 0 then
    Result := Format('%s  %s, %s used  %s', [#$2039, StoreText(Int64(StoreBudgetMB) * 1024 * 1024),
      StoreText(FStoreUsed), #$203A])
  else
    Result := Format('%s  %s  %s', [#$2039, StoreText(Int64(StoreBudgetMB) * 1024 * 1024), #$203A]);
end;

function TfrmMain.StorePlaceName(AIndex: Integer): string;
var
  P: string;
begin
  Result := '';
  if (AIndex < 0) or (AIndex > High(FStorePlaces)) then
    Exit;
  P := FStorePlaces[AIndex].Place;
  if P = '' then
  begin
    if SteamOnDeck then
      Result := 'This Steam Deck'
    else
      Result := 'This ' + DeviceWord;
  end
  // Windows: 'E:\'
  else if (Length(P) >= 2) and (Length(P) <= 3) and (P[2] = ':') then
    Result := 'Drive ' + Copy(P, 1, 2)
  else
    Result := ExtractFileName(ExcludeTrailingPathDelimiter(P));
  if Result = '' then
    Result := P;
end;

function TfrmMain.StorePlaceUse(AIndex: Integer; out ABooks, ACache, AFree: Int64;
  out ANBooks, ANCache: Integer): Boolean;
var
  P: string;
  {$IF not Defined(ANDROID) and not Defined(IOS)}
  F: string;
  {$ENDIF}
begin
  ABooks := 0;
  ACache := 0;
  AFree := -1;
  ANBooks := 0;
  ANCache := 0;
  Result := False;
  if (AIndex < 0) or (AIndex > High(FStorePlaces)) then
    Exit;
  P := FStorePlaces[AIndex].Place;
  if P = '' then
  begin
    {$IF Defined(ANDROID) or Defined(IOS)}
    // a phone's Books folder is the reader's own
    ABooks := StoreFolderBytes(FBooksFolder, '*.epub', ANBooks);
    {$ELSE}
    // a desktop's Books folder holds EpubBuilder's books too: only what
    // Download book wrote (zip 648)
    for F in FDownloads do
      if FileExists(F) then
      begin
        Inc(ABooks, TFile.GetSize(F));
        Inc(ANBooks);
      end;
    {$ENDIF}
    ACache := StoreFolderBytes(StreamCacheFolder, '*.epub', ANCache);
    AFree := StoreFree(FBooksFolder);
    Result := True;
    Exit;
  end;
  // a drive taken out, a folder's share gone: away
  if not DirectoryExists(P) then
    Exit;
  ABooks := StoreFolderBytes(StorePlaceBooks(P, FBooksFolder), '*.epub', ANBooks);
  ACache := StoreFolderBytes(StorePlaceCache(P, StreamCacheFolder), '*.epub', ANCache);
  AFree := StoreFree(P);
  Result := True;
end;

procedure TfrmMain.ShowStoragePage(ASel: Integer);
var
  Items: TArray<TPadMenuItem>;
  I, NB, NC, Off, Sel: Integer;
  Books, Cache, Free_: Int64;
  Value: string;
begin
  FStorePlaces := StorePlacesMerged(FStorePlaces, StoreDrivesFound);
  Items := nil;
  FStoreRows := nil;
  Off := 0;
  // the places ON, in their order of use (zip 676: the ones off are under
  // Other drives - a computer has many drives)
  for I := 0 to High(FStorePlaces) do
  begin
    if not FStorePlaces[I].Used then
    begin
      Inc(Off);
      Continue;
    end;
    if not StorePlaceUse(I, Books, Cache, Free_, NB, NC) then
      Value := 'not here now'
    else
      Value := Format('books %s, cache %s, %s free', [StoreText(Books), StoreText(Cache), StoreText(Free_)]);
    Items := Items + [TPadMenu.Item(StorePlaceName(I), Value)];
    FStoreRows := FStoreRows + [I];
  end;
  if Off > 0 then
  begin
    Items := Items + [TPadMenu.Item('Other drives', Format('%d %s', [Off, #$203A]))];
    FStoreRows := FStoreRows + [STORE_ROW_OTHERS];
  end;
  Items := Items + [TPadMenu.Item('Book indexes', StoreIndexesValue)];
  FStoreRows := FStoreRows + [STORE_ROW_INDEXES];
  Items := Items + [TPadMenu.Item('Back')];
  FStoreRows := FStoreRows + [STORE_ROW_BACK];
  Sel := 0;
  for I := 0 to High(FStoreRows) do
    if FStoreRows[I] = ASel then
      Sel := I;
  FMenuMode := MODE_STORAGE;
  PadMenuColors;
  FPadMenu.Show('Storage', Items, Sel, Format('In this order. %s is always left free on each.',
    [StoreText(STORE_RESERVE)]));
end;

procedure TfrmMain.ShowStoreOthers(ASelPlace: Integer);
var
  Items: TArray<TPadMenuItem>;
  I, NB, NC, Sel: Integer;
  Books, Cache, Free_: Int64;
  Value: string;
begin
  Items := nil;
  FStoreOthers := nil;
  Sel := 0;
  for I := 0 to High(FStorePlaces) do
  begin
    if FStorePlaces[I].Used then
      Continue;
    if not StorePlaceUse(I, Books, Cache, Free_, NB, NC) then
      Value := 'not here now'
    else if NB + NC > 0 then
      // turned off with books on it: still read
      Value := Format('off - books %s, cache %s', [StoreText(Books), StoreText(Cache)])
    else
      Value := Format('off - %s free', [StoreText(Free_)]);
    if I = ASelPlace then
      Sel := Length(Items);
    Items := Items + [TPadMenu.Item(StorePlaceName(I), Value)];
    FStoreOthers := FStoreOthers + [I];
  end;
  Items := Items + [TPadMenu.Item('Back')];
  FStoreOthers := FStoreOthers + [-1];
  FMenuMode := MODE_STORE_OTHERS;
  PadMenuColors;
  FPadMenu.Show('Other drives', Items, Sel, 'Off: nothing new is kept there. Choose one to turn it on.');
end;

procedure TfrmMain.StoreOthersChosen(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FStoreOthers)) then
    Exit;
  if FStoreOthers[AIndex] < 0 then
    ShowStoragePage(STORE_ROW_OTHERS)
  else
    ShowStorePlace(FStoreOthers[AIndex], PLACE_ROW_ON);
end;

procedure TfrmMain.StorePlaceBack;
begin
  if (FStorePlace >= 0) and (FStorePlace <= High(FStorePlaces)) and not FStorePlaces[FStorePlace].Used then
    ShowStoreOthers(FStorePlace)
  else
    ShowStoragePage(FStorePlace);
end;

procedure TfrmMain.ShowStorePlace(AIndex, ASelKind: Integer);
var
  Items: TArray<TPadMenuItem>;
  P: TStorePlace;
  NB, NC, I, Sel, Prev, Next: Integer;
  Books, Cache, Free_: Int64;
  Here: Boolean;
  Foot: string;

  procedure AddRow(AKind: Integer; const AItem: TPadMenuItem);
  begin
    Items := Items + [AItem];
    FPlaceRows := FPlaceRows + [AKind];
  end;

begin
  if (AIndex < 0) or (AIndex > High(FStorePlaces)) then
  begin
    ShowStoragePage(0);
    Exit;
  end;
  FStorePlace := AIndex;
  P := FStorePlaces[AIndex];
  Here := StorePlaceUse(AIndex, Books, Cache, Free_, NB, NC);
  Items := nil;
  FPlaceRows := nil;
  if P.Place = '' then
    AddRow(PLACE_ROW_ON, TPadMenu.Item('Use this place', 'always'))
  else if P.Used then
    AddRow(PLACE_ROW_ON, TPadMenu.Item('Use this place', 'On'))
  else
    AddRow(PLACE_ROW_ON, TPadMenu.Item('Use this place', 'Off'));
  AddRow(PLACE_ROW_DOWNLOADS, TPadMenu.Item('Downloads up to', Format('%s  %s  %s', [#$2039,
    StoreLimitText(P.DownloadsMB), #$203A])));
  AddRow(PLACE_ROW_CACHE, TPadMenu.Item('Cache up to', Format('%s  %s  %s', [#$2039, StoreLimitText(P.CacheMB),
    #$203A])));
  // the order is of the places ON (zip 676): their neighbours there
  if P.Used then
  begin
    Prev := -1;
    for I := AIndex - 1 downto 0 do
      if (Prev < 0) and FStorePlaces[I].Used then
        Prev := I;
    Next := -1;
    for I := AIndex + 1 to High(FStorePlaces) do
      if (Next < 0) and FStorePlaces[I].Used then
        Next := I;
    if Prev >= 0 then
      AddRow(PLACE_ROW_UP, TPadMenu.Item('Move up', 'used before ' + StorePlaceName(Prev)));
    if Next >= 0 then
      AddRow(PLACE_ROW_LATER, TPadMenu.Item('Move down', 'used after ' + StorePlaceName(Next)));
  end;
  if NC > 0 then
    AddRow(PLACE_ROW_CLEAR, TPadMenu.Item('Clear the cache here', StoreText(Cache)));
  AddRow(PLACE_ROW_BACK, TPadMenu.Item('Back'));
  Sel := 0;
  for I := 0 to High(FPlaceRows) do
    if FPlaceRows[I] = ASelKind then
      Sel := I;
  if not Here then
    Foot := 'Not here now - what it holds is kept for when it is back.'
  else
    Foot := Format('Books %s (%d), cache %s (%d), %s free. %s is always left free.', [StoreText(Books), NB,
      StoreText(Cache), NC, StoreText(Free_), StoreText(STORE_RESERVE)]);
  FMenuMode := MODE_STORE_PLACE;
  PadMenuColors;
  FPadMenu.Show(StorePlaceName(AIndex), Items, Sel, Foot);
end;

procedure TfrmMain.StorageChosen(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FStoreRows)) then
    Exit;
  case FStoreRows[AIndex] of
    STORE_ROW_BACK:
      begin
        ShowPadMenu;
        SelectMain(MENU_STORE);
      end;
    // a tap (or OK) is a step up; on the value's arrow back a step down
    // (as the old Book storage row, zip 421)
    STORE_ROW_INDEXES:
      StepStore(IfThen(FPadMenu.TapBack, -1, 1));
    STORE_ROW_OTHERS:
      ShowStoreOthers(-1);
  else
    ShowStorePlace(FStoreRows[AIndex], PLACE_ROW_ON);
  end;
end;

procedure TfrmMain.StorePlaceStep(ADelta: Integer);
var
  Kind, I, Last: Integer;
  T: TStorePlace;
  Targets: TArray<TStoreTarget>;
  Keep: string;
begin
  if (FStorePlace < 0) or (FStorePlace > High(FStorePlaces)) or (FPadMenu.Selected < 0) or
    (FPadMenu.Selected > High(FPlaceRows)) then
    Exit;
  Kind := FPlaceRows[FPadMenu.Selected];
  case Kind of
    PLACE_ROW_ON:
      begin
        // this device's own is always used
        if FStorePlaces[FStorePlace].Place = '' then
          Exit;
        if FStorePlaces[FStorePlace].Used then
          FStorePlaces[FStorePlace].Used := False
        else
        begin
          // turned on: LAST in the order of the places on (zip 676)
          T := FStorePlaces[FStorePlace];
          T.Used := True;
          Delete(FStorePlaces, FStorePlace, 1);
          Last := -1;
          for I := 0 to High(FStorePlaces) do
            if FStorePlaces[I].Used then
              Last := I;
          Insert(T, FStorePlaces, Last + 1);
          FStorePlace := Last + 1;
        end;
      end;
    PLACE_ROW_DOWNLOADS:
      FStorePlaces[FStorePlace].DownloadsMB := StoreLimitStep(FStorePlaces[FStorePlace].DownloadsMB, ADelta);
    PLACE_ROW_CACHE:
      FStorePlaces[FStorePlace].CacheMB := StoreLimitStep(FStorePlaces[FStorePlace].CacheMB, ADelta);
  else
    Exit;
  end;
  // a cache limit lowered (or Off): the copies over it go at once - the
  // least used first, never the open book's (zip 679, Storage rule 6); the
  // Cached marks with them
  if Kind = PLACE_ROW_CACHE then
  begin
    Targets := StoreTargets;
    Keep := '';
    if (EpubUnum1.Book <> nil) and IsStreamName(FBookFile) then
      Keep := StreamCopyFile(FBookFile);
    if (FStorePlace <= High(Targets)) and (StoreTrimCache(Targets[FStorePlace], Keep) > 0) and LibraryShowing and
      not FOpening then
      ShowLibrary;
  end;
  DebugLog(Format('storage: %s - used %s, downloads up to %s, cache up to %s', [StorePlaceName(FStorePlace),
    BoolToStr(FStorePlaces[FStorePlace].Used, True), StoreLimitText(FStorePlaces[FStorePlace].DownloadsMB),
    StoreLimitText(FStorePlaces[FStorePlace].CacheMB)]));
  SaveSettings;
  ShowStorePlace(FStorePlace, Kind);
end;

procedure TfrmMain.StorePlaceChosen(AIndex: Integer);
var
  Kind, Other, I: Integer;
  T: TStorePlace;
  Books, Cache, Free_: Int64;
  NB, NC: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FPlaceRows)) or (FStorePlace < 0) or (FStorePlace > High(FStorePlaces)) then
    Exit;
  Kind := FPlaceRows[AIndex];
  case Kind of
    // a tap (or OK) is a step up; on the value's arrow back a step down
    PLACE_ROW_ON, PLACE_ROW_DOWNLOADS, PLACE_ROW_CACHE:
      StorePlaceStep(IfThen(FPadMenu.TapBack, -1, 1));
    PLACE_ROW_UP, PLACE_ROW_LATER:
      begin
        // the neighbour among the places ON (zip 676)
        Other := -1;
        if Kind = PLACE_ROW_UP then
        begin
          for I := FStorePlace - 1 downto 0 do
            if (Other < 0) and FStorePlaces[I].Used then
              Other := I;
        end
        else
          for I := FStorePlace + 1 to High(FStorePlaces) do
            if (Other < 0) and FStorePlaces[I].Used then
              Other := I;
        if Other < 0 then
          Exit;
        T := FStorePlaces[Other];
        FStorePlaces[Other] := FStorePlaces[FStorePlace];
        FStorePlaces[FStorePlace] := T;
        DebugLog(Format('storage: %s moved to place %d of %d in the order', [StorePlaceName(Other), Other + 1,
          Length(FStorePlaces)]));
        SaveSettings;
        ShowStorePlace(Other, Kind);
      end;
    PLACE_ROW_CLEAR:
      begin
        StorePlaceUse(FStorePlace, Books, Cache, Free_, NB, NC);
        FMenuMode := MODE_STORE_CLEAR;
        PadMenuColors;
        FPadMenu.ShowText('Clear the cache here', Format('The cached copies on %s (%d, %s) are deleted - the ' +
          'books stay in their libraries and are read from their servers again, a new copy kept as they are ' +
          'played. The open book''s copy is kept.', [StorePlaceName(FStorePlace), NC, StoreText(Cache)]),
          [TPadMenu.Item('Clear'), TPadMenu.Item('Keep')], 1, '');
      end;
    PLACE_ROW_BACK:
      StorePlaceBack;
  end;
end;

procedure TfrmMain.ClearStoreCache(AIndex: Integer);
var
  Folder, Keep, F: string;
  Freed: Int64;
  N: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FStorePlaces)) then
    Exit;
  Folder := StorePlaceCache(FStorePlaces[AIndex].Place, StreamCacheFolder);
  // the open book is being read from its copy
  Keep := '';
  if (EpubUnum1.Book <> nil) and IsStreamName(FBookFile) then
    Keep := StreamCopyFile(FBookFile);
  Freed := 0;
  N := 0;
  if (Folder <> '') and TDirectory.Exists(Folder) then
    for F in TDirectory.GetFiles(Folder, '*.epub') do
    begin
      // whole copies only: a .part is a copy being fetched now
      if not SameText(ExtractFileExt(F), '.epub') or ((Keep <> '') and SameFileName(F, Keep)) then
        Continue;
      try
        Inc(Freed, TFile.GetSize(F));
        if System.SysUtils.DeleteFile(F) then
          Inc(N);
      except
        on E: Exception do
          DebugLog('storage: ' + F + ' not deleted: ' + E.Message);
      end;
    end;
  DebugLog(Format('storage: %s - its cache cleared, %d cop(ies), %s (the open book''s kept: %s)',
    [StorePlaceName(AIndex), N, StoreText(Freed), BoolToStr(Keep <> '', True)]));
  // the covers' "Cached" marks go with them, and the Cached library's
  // books (the owner 12:52: "Remember to update cached markers"): listed
  // again, not only redrawn - then the page over it again
  if LibraryShowing and not FOpening then
    ShowLibrary;
  ShowStorePlace(AIndex, PLACE_ROW_CACHE);
end;

procedure TfrmMain.EnsureLibraryMeta;
var
  I, N: Integer;
  Tick: Cardinal;
  Book: TEpubBook;
  Held: Boolean;
begin
  N := 0;
  Tick := TThread.GetTickCount;
  for I := 0 to High(FRecent) do
    if not FRecent[I].Meta and (BookState(FRecent[I].FileName) <> bsGone) then
    begin
      Book := nil;
      Held := False;
      try
        try
          BookOpenPath(FRecent[I].FileName);
          Held := True;
          Book := TEpubBook.CreateHeader(FRecent[I].FileName);
          SetBookMeta(FRecent[I], Book);
          Inc(N);
        except
          on E: Exception do
          begin
            DebugLog('library: ' + FRecent[I].FileName + ' - its details not read: ' + E.Message);
            // not tried again at every showing
            FRecent[I].Meta := True;
          end;
        end;
      finally
        Book.Free;
        if Held then
          BookRelease(FRecent[I].FileName);
      end;
    end;
  if N = 0 then
    Exit;
  DebugLog(Format('library: the details of %d book(s) read for the order (%d ms)', [N,
    TThread.GetTickCount - Tick]));
  SaveSettings;
end;

function TfrmMain.LibraryOrder: TArray<Integer>;
begin
  // the order itself: uReaderSettings (zip 420)
  Result := LibraryOrderOf(FRecent, FLibrarySort);
end;

procedure TfrmMain.SetLibrarySort(ASort: TLibrarySort);
var
  Sort: TLibrarySort;
begin
  FLibrarySort := ASort;
  DebugLog('library: in order of ' + LIBRARY_SORT_KEYS[ASort]);
  for Sort := Low(TLibrarySort) to High(TLibrarySort) do
    if miSort[Sort] <> nil then
      miSort[Sort].IsChecked := Sort = FLibrarySort;
  SaveSettings;
  // shown again in the new order (not while a book is being opened) -
  // drawn, nothing listed anew (zip 535)
  if LibraryShowing and not FOpening then
    RedrawLibrary;
end;

procedure TfrmMain.miSortClick(Sender: TObject);
begin
  if Sender is TMenuItem then
    SetLibrarySort(TLibrarySort(TMenuItem(Sender).Tag));
end;

procedure TfrmMain.CheckHighlightMenu;
var
  U: THighlightUnit;
begin
  for U := Low(THighlightUnit) to High(THighlightUnit) do
    if miHigh[U] <> nil then
      miHigh[U].IsChecked := U = FHighUnit;
  // with the word alone, the other two say nothing
  if miHighTrailing <> nil then
  begin
    miHighTrailing.IsChecked := FHighTrailing;
    miHighTrailing.Enabled := FHighUnit <> huWord;
  end;
  if miHighWord <> nil then
  begin
    miHighWord.IsChecked := FHighWord;
    miHighWord.Enabled := FHighUnit <> huWord;
  end;
end;

procedure TfrmMain.SetPlayBackground(AOn: Boolean);
begin
  FPlayBackground := AOn;
  if AOn then
    DebugLog('menu: play in the background on')
  else
    DebugLog('menu: play in the background off');
  SaveSettings;
end;

procedure TfrmMain.SetHighlight(AUnit: THighlightUnit; ATrailing, AWord: Boolean);
const
  YES_NO: array[Boolean] of string = ('no', 'yes');
begin
  FHighUnit := AUnit;
  FHighTrailing := ATrailing;
  FHighWord := AWord;
  FHiUnit := -1;
  DebugLog(Format('highlight: %s, trailing %s, word %s', [HIGHLIGHT_KEYS[AUnit], YES_NO[ATrailing],
    YES_NO[AWord]]));
  CheckHighlightMenu;
  SaveSettings;
  // the word being read (or where Play starts) in the new way
  if (EpubUnum1.Book <> nil) and not FLearn and (FClip >= 0) and (FClip < Length(FClipFirst)) and
    (FClipFirst[FClip] >= 0) then
    ShowReadHighlight(FClipFirst[FClip], FClipLast[FClip]);
end;

procedure TfrmMain.miHighClick(Sender: TObject);
begin
  if Sender is TMenuItem then
    SetHighlight(THighlightUnit(TMenuItem(Sender).Tag), FHighTrailing, FHighWord);
end;

procedure TfrmMain.StepHighlight(ADelta: Integer);
var
  Was: THighlightUnit;
begin
  Was := FHighUnit;
  SetHighlight(THighlightUnit((Ord(FHighUnit) + ADelta + Ord(High(THighlightUnit)) + 1) mod
    (Ord(High(THighlightUnit)) + 1)), FHighTrailing, FHighWord);
  // to or from the word alone: the two rows under it faded or not - the
  // menu made again, on this row
  if (Was = huWord) <> (FHighUnit = huWord) then
  begin
    ShowPadMenu;
    SelectMain(MENU_HIGHLIGHT);
  end
  else
    SetMainValue(MENU_HIGHLIGHT);
end;

procedure TfrmMain.miHighTrailingClick(Sender: TObject);
begin
  SetHighlight(FHighUnit, not FHighTrailing, FHighWord);
end;

procedure TfrmMain.miHighWordClick(Sender: TObject);
begin
  SetHighlight(FHighUnit, FHighTrailing, not FHighWord);
end;

procedure TfrmMain.ShowReadHighlight(AFirst, ALast: Integer);
const
  { Each choice's unit, -1 = the word alone. }
  UNIT_OF: array[THighlightUnit] of Integer = (-1, UNIT_PHRASE, UNIT_SENTENCE);
var
  U, First, Last: Integer;
begin
  U := UNIT_OF[FHighUnit];
  // the word alone (and Learn to read has its own highlighting)
  if (U < 0) or FLearn or (AFirst < 0) then
  begin
    View1.HighlightUnit(-1, -1);
    View1.Highlight(AFirst, ALast);
    Exit;
  end;
  // the phrase / sentence: looked for only when the word has left the
  // last one
  if (U <> FHiUnit) or (AFirst < FHiFirst) or (AFirst > FHiLast) then
  begin
    FHiFirst := UnitStartOf(AFirst, U);
    FHiLast := UnitEndOf(FHiFirst, U);
    FHiUnit := U;
  end;
  First := FHiFirst;
  if FHighTrailing then
    Last := ALast
  else
    Last := Max(FHiLast, ALast);
  if FHighWord then
  begin
    View1.HighlightUnit(First, Last);
    View1.Highlight(AFirst, ALast);
  end
  else
  begin
    // one colour: the word's
    View1.HighlightUnit(-1, -1);
    View1.Highlight(First, Last);
  end;
end;

procedure TfrmMain.DropDoubleBooks;
var
  I, J, N: Integer;
begin
  N := 0;
  for I := High(FRecent) downto 1 do
    for J := 0 to I - 1 do
      // one entry per book (zip 533: by its identity - BookKey)
      if SameBookKey(FRecent[J].FileName, FRecent[I].FileName) then
      begin
        Delete(FRecent, I, 1);
        Inc(N);
        Break;
      end;
  if N > 0 then
    DebugLog(Format('library: %d double(s) taken out', [N]));
end;

procedure TfrmMain.AddScanned(const AFileName: string; AHold: Boolean);
var
  R: TRecentBook;
  Book: TEpubBook;
  Held: Boolean;
begin
  Held := False;
  // never twice
  if RecentIndex(AFileName) >= 0 then
    Exit;
  R := Default(TRecentBook);
  R.FileName := AFileName;
  R.Title := '';
  R.Word := -1;
  R.Doc := -1;
  R.DocWord := -1;
  // its title (the book opened without its text)
  Book := nil;
  try
    try
      // the package only (CreateHeader, zip 324): Create read the timing
      // of every word as well, 2.3 s for a long book
      BookOpenPath(AFileName);
      Held := True;
      Book := TEpubBook.CreateHeader(AFileName);
      R.Title := Book.Title;
      SetBookMeta(R, Book);
      // its cover while it is open (ShowLibrary would open it once more)
      EnsureCover(AFileName, Book, R.Title);
    except
      on E: Exception do
        DebugLog('library: ' + AFileName + ' not read: ' + E.Message);
    end;
  finally
    Book.Free;
    if Held then
      BookRelease(AFileName);
  end;
  if AHold then
  begin
    FScanDone := FScanDone + [R];
    DebugLog('library: read, to be added with its batch - ' + AFileName);
    Exit;
  end;
  // after the book read last (the library shows it large), else first
  // (no limit to the library's books since zip 558)
  Insert(R, FRecent, Min(1, Length(FRecent)));
  // where it came from, said right (zip 485: a web library's book was
  // logged as EpubBuilder's)
  if IsStreamName(AFileName) then
    DebugLog('library: added from ' + StreamFolderName(AFileName) + ' - ' + AFileName)
  else
    DebugLog('library: added from EpubBuilder''s output or a books folder - ' + AFileName);
end;

procedure TfrmMain.tmScanTimer(Sender: TObject);
var
  Name: string;
begin
  tmScan.Enabled := False;
  // one at a time: ScanReadDone starts the next
  if FScanReading then
    Exit;
  Name := '';
  while (Name = '') and (Length(FScanQueue) > 0) do
  begin
    Name := FScanQueue[0];
    Delete(FScanQueue, 0, 1);
    // never twice
    if RecentIndex(Name) >= 0 then
      Name := '';
  end;
  if Name = '' then
  begin
    if Length(FScanDone) > 0 then
      ScanBatchDone;
    Exit;
  end;
  LibraryNote(Format('Reading new books: %d of %d', [Length(FScanDone) + 1, FScanTotal]));
  // read, but not shown yet: the library on the screen stays as it is
  // until the whole batch is in (owner, 2026-11-25: "the screen changing
  // constantly ... visible order change only happens once")
  ScanRead(Name);
  ScanFrame;
end;

procedure TfrmMain.ScanRead(const AName: string);
var
  Name: string;
begin
  FScanReading := True;
  FScanCurrent := AName;
  Name := AName;
  // (the book's header and its cover's bytes only: FMX's bitmaps are made
  // back in the window's thread, ScanReadDone)
  TThread.CreateAnonymousThread(
    procedure
    var
      R: TRecentBook;
      Book: TEpubBook;
      Held: Boolean;
      Cover: TBytes;
      Err: string;
      Tick: UInt64;
    begin
      R := Default(TRecentBook);
      R.FileName := Name;
      R.Title := '';
      R.Word := -1;
      R.Doc := -1;
      R.DocWord := -1;
      Cover := nil;
      Err := '';
      Held := False;
      Book := nil;
      Tick := TThread.GetTickCount64;
      try
        try
          // the package only (CreateHeader, zip 324)
          BookOpenPath(Name);
          Held := True;
          Book := TEpubBook.CreateHeader(Name);
          R.Title := Book.Title;
          SetBookMeta(R, Book);
          // its cover's picture, when the cover is not made yet
          if not FileExists(CoverFile(Name)) and (Book.CoverPath <> '') then
            try
              Cover := Book.ReadResource(Book.CoverPath);
            except
              on E: Exception do
                DebugLog('cover: the book''s picture not read - ' + E.Message);
            end;
        except
          on E: Exception do
            Err := E.Message;
        end;
      finally
        Book.Free;
        if Held then
          BookRelease(Name);
      end;
      Tick := TThread.GetTickCount64 - Tick;
      TThread.Queue(nil,
        procedure
        begin
          ScanReadDone(R, Cover, Err, Tick);
        end);
    end).Start;
end;

procedure TfrmMain.ScanReadDone(const R: TRecentBook; const ACover: TBytes; const AError: string; AMs: UInt64);
begin
  FScanReading := False;
  FScanCurrent := '';
  if AError <> '' then
    DebugLog('library: ' + R.FileName + ' not read: ' + AError)
  else
  begin
    DebugLog(Format('library: read in its thread in %d ms, to be added with its batch - %s', [AMs, R.FileName]));
    SaveCoverFrom(R.FileName, ACover, R.Title, R.Author);
  end;
  // (as AddScanned: a book that could not be read is listed all the same)
  if RecentIndex(R.FileName) < 0 then
    FScanDone := FScanDone + [R];
  if Length(FScanQueue) > 0 then
  begin
    ScanFrame;
    tmScan.Enabled := True;
    Exit;
  end;
  ScanBatchDone;
end;

procedure TfrmMain.ScanBatchDone;
var
  I, At: Integer;
begin
  // the batch, in its order, after the book read last
  At := Min(1, Length(FRecent));
  for I := 0 to High(FScanDone) do
    if RecentIndex(FScanDone[I].FileName) < 0 then
    begin
      Insert(FScanDone[I], FRecent, At);
      Inc(At);
    end;
  DebugLog(Format('library: %d new book(s) read and added', [Length(FScanDone)]));
  // the background prepares them, after its quiet time
  if FPrep <> nil then
  begin
    FPrep.Hold(PREP_QUIET_MS);
    PrepList;
  end;
  FScanDone := nil;
  BuildRecentMenu;
  LibraryNote('');
  // kept now: an app on a phone is ended without being closed
  SaveSettings;
  // "Adding books" gone (nothing left to read)
  ScanFrame;
  // the one change on the screen (not while a book is being opened)
  if LibraryShowing and not tmLibrary.Enabled and not FOpening then
    ShowLibrary;
end;

procedure TfrmMain.miLibraryClick(Sender: TObject);
begin
  if LibraryShowing then
    HideLibrary
  else
    ShowLibrary;
end;

procedure TfrmMain.miSelectLibraryClick(Sender: TObject);
begin
  if FPadMenu = nil then
    Exit;
  if not LibraryShowing then
    ShowLibrary;
  ShowLibraryChooser;
end;

function TfrmMain.LibraryListedCount(const ALibrary: string): Integer;
var
  I: Integer;
begin
  Result := 0;
  if SameText(ALibrary, LIBRARY_DOWNLOADED) or SameText(ALibrary, LIBRARY_CACHED) then
    Exit;
  for I := 0 to High(FFolderBooks) do
    if SameText(StreamLibraryOf(FFolderBooks[I]), ALibrary) then
      Inc(Result);
end;

function TfrmMain.BookOnAwayVolume(const AName: string): Boolean;
var
  T: string;
begin
  Result := False;
  // a file of a Books folder on a card or drive taken out (zip 501)
  if not IsBookAddress(AName) then
    Exit(OnMissingVolume(AName) and not FileExists(AName));
  if IsStreamName(AName) then
    Exit;
  for T in FAwayTrees do
    if BookInFolder(AName, T) then
      Exit(True);
end;

procedure TfrmMain.TvMoveText(AStep: Integer);

  { The word nearest the middle of the page: the middle line first, then
    the lines below and above it, at a few places across (a short line,
    a gap between paragraphs).
    @returns(the word, -1 when none) }
  function MiddleWord: Integer;
  const
    ACROSS: array[0..3] of Single = (0.5, 0.3, 0.15, 0.7);
  var
    Step, Off, Y: Single;
    K, Sign: Integer;
    F: Single;
  begin
    Result := -1;
    Step := View1.FontSize;
    if Step < 8 then
      Step := 8;
    Off := 0;
    while Off < View1.Height / 2 do
    begin
      for Sign := 0 to 1 do
      begin
        if (Sign = 1) and (Off = 0) then
          Continue;
        if Sign = 0 then
          Y := View1.Height / 2 + Off
        else
          Y := View1.Height / 2 - Off;
        for K := 0 to High(ACROSS) do
        begin
          F := ACROSS[K];
          Result := View1.WordAt(View1.Width * F, Y);
          if Result >= 0 then
            Exit;
        end;
      end;
      Off := Off + Step;
    end;
  end;

var
  B: TEpubBook;
  W, P, C: Integer;
  Key: string;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (Length(B.Clips) = 0) then
    Exit;
  // from the word being read, else the one in the middle of the page
  W := CurrentWord;
  if W < 0 then
  begin
    W := MiddleWord;
    if W < 0 then
      Exit;
    if AStep = 0 then
    begin
      // nothing lit (Left / Right): the sentence there
      C := ClipFromWord(UnitStartOf(W, UNIT_SENTENCE));
      if C >= 0 then
        GoClip(C);
      Exit;
    end;
  end;
  // A PARAGRAPH at a time, from its first sentence (zip 500 - the Apple
  // TV's block; owner 12:35: zip 498's word in the middle of the page was
  // "erratic ... sometimes they end up half way thru a sentence"): Down
  // the next paragraph, Up the one before this one - past a paragraph
  // with no sound (a heading) to one that has
  C := -1;
  if AStep > 0 then
  begin
    P := UnitEndOf(W, UNIT_PARAGRAPH) + 1;
    if P < B.WordCount then
      C := ClipFromWord(P);
  end
  else if AStep < 0 then
  begin
    P := UnitStartOf(W, UNIT_PARAGRAPH);
    while P > 0 do
    begin
      P := UnitStartOf(P - 1, UNIT_PARAGRAPH);
      C := ClipFromWord(P);
      if (C >= 0) and ((FClip < 0) or (C < FClip)) then
        Break;
      C := -1;
    end;
  end;
  if (C < 0) or (C = FClip) then
    Exit;
  if AStep < 0 then
    Key := 'Up - the paragraph before'
  else
    Key := 'Down - the next paragraph';
  // (a TV's remote, and a game pad since zip 570)
  DebugLog(Format('pad / remote: %s, from clip %d', [Key, C]));
  GoClip(C);
end;

procedure TfrmMain.DownloadBookTo(const ABook, AFolder: string);
var
  Title, Book: string;
  Size, Free_: Int64;
  I: Integer;
begin
  Title := ChangeFileExt(BookFileName(ABook), '');
  I := RecentIndexOf(FRecent, ABook);
  if (I >= 0) and (FRecent[I].Title <> '') then
    Title := FRecent[I].Title;
  Size := StreamBookSize(ABook);
  // the room first (owner 19:04: "check space before download then
  // proceed if OK or refuse if storage issue")
  ForceDirectories(AFolder);
  Free_ := LinkFreeSpace(AFolder);
  if (Free_ >= 0) and (Free_ - Size < STREAM_KEEP_FREE) then
  begin
    DebugLog(Format('download: %s not downloaded - %s needed, %s free, %s always left free', [Title,
      StoreText(Size), StoreText(Free_), StoreText(STREAM_KEEP_FREE)]));
    Say('No room for this book', Format('"%s" is %s. %s has %s free, and EpubReader always leaves %s ' +
      'free on it - so it is not downloaded. It can still be read from %s. Make room (Book storage, ' +
      'Remove the copy on this device, other apps) and download it again.', [Title, StoreText(Size),
      DownloadPlaceName(AFolder), StoreText(Free_), StoreText(STREAM_KEEP_FREE), StreamFolderName(ABook)]));
    Exit;
  end;
  Book := ABook;
  {$IF not Defined(ANDROID)}
  // the place downloaded to last: first in Download to next time (zip 683;
  // Android keeps its own in DownloadToChosen)
  if not SameText(FDownloadTo, AFolder) then
  begin
    FDownloadTo := AFolder;
    SaveSettings;
  end;
  {$ENDIF}
  StreamDownloadBook(ABook, AFolder,
    procedure(AFile, AWhy: string)
    begin
      // downloaded: the cache's copy goes (zip 497 - the Fire TV kept a
      // 523 MB book twice) - not the open book's: it is read from the
      // copy until it is opened again, and Play would fetch it again
      if (AFile <> '') and not SameText(Book, FBookFile) then
        StreamDropCopy(Book);
      DownloadUnwatch(Book);
      BookDownloaded(Title, AFile, AWhy);
    end);
  // no note to answer (owner 14:03: "when you start a copy the dialog
  // should close (no having to press done) and a progress bar should be
  // shown"): the menu closed, the bar at the foot until it is in - then
  // the library shows it in Downloaded (BookDownloaded)
  if (FPadMenu <> nil) and FPadMenu.Showing then
    FPadMenu.Hide;
  DownloadWatch(Book, Title, DownloadPlaceName(AFolder));
end;

function TfrmMain.OwnBooksFolders: TArray<string>;
{$IFDEF ANDROID}
var
  Vols: TArray<string>;
  I: Integer;
  F: string;
{$ENDIF}
begin
  Result := [FBooksFolder];
  {$IFDEF ANDROID}
  // the other volumes' app folders: <volume>/Android/data/<app>/files,
  // and EpubUnum/Books in each as in the built-in one
  Vols := StorageFolders;
  for I := 1 to High(Vols) do
  begin
    F := System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(Vols[I], 'EpubUnum'), 'Books');
    if not SameFileName(ExcludeTrailingPathDelimiter(F), ExcludeTrailingPathDelimiter(FBooksFolder)) then
      Result := Result + [F];
  end;
  {$ENDIF}
end;

function TfrmMain.OnMissingVolume(const AName: string): Boolean;
{$IFDEF ANDROID}
var
  Rest: string;
  P: Integer;
{$ENDIF}
begin
  Result := False;
  {$IFDEF ANDROID}
  // /storage/<volume>/... - not the built-in /storage/emulated/
  if IsBookAddress(AName) or not AName.StartsWith('/storage/') or AName.StartsWith('/storage/emulated/') or
    AName.StartsWith('/storage/self/') then
    Exit;
  Rest := Copy(AName, Length('/storage/') + 1, MaxInt);
  P := Pos('/', Rest);
  if P <= 1 then
    Exit;
  Result := not TDirectory.Exists('/storage/' + Copy(Rest, 1, P - 1));
  {$ENDIF}
end;

function TfrmMain.DownloadPlaceName(const AFolder: string): string;
var
  Rest: string;
  P: Integer;
  {$IF not Defined(ANDROID)}
  T: TStoreTarget;
  {$ENDIF}
begin
  {$IF not Defined(ANDROID)}
  // a storage place's own name (zip 682: a drive was "Drive")
  for T in StoreTargets do
    if SameFileName(ExcludeTrailingPathDelimiter(AFolder), ExcludeTrailingPathDelimiter(T.Books)) then
      Exit(T.Name);
  {$ENDIF}
  if SameFileName(ExcludeTrailingPathDelimiter(AFolder), ExcludeTrailingPathDelimiter(FBooksFolder)) then
    Exit('This ' + DeviceWord);
  // the system's own name for it ("SanDisk USB drive", "SD card" - zip
  // 511, owner 13:57: "Drive A090-7C7A" is "Not the most human friendly
  // way to describe a storage location"); the volume's id when none
  Result := StorageName(AFolder);
  if Result <> '' then
    Exit;
  Result := 'Drive';
  if AFolder.StartsWith('/storage/') then
  begin
    Rest := Copy(AFolder, Length('/storage/') + 1, MaxInt);
    P := Pos('/', Rest);
    if P > 1 then
      Result := 'Drive ' + Copy(Rest, 1, P - 1);
  end;
end;

procedure TfrmMain.DownloadToChosen(AIndex: Integer);
var
  Book, Folder: string;
  {$IF not Defined(ANDROID)}
  Keep, Why: string;
  {$ENDIF}
begin
  Book := FDownloadBook;
  FDownloadBook := '';
  if (AIndex < 0) or (AIndex > High(FDownloadPlaces)) or (Book = '') then
  begin
    // Back
    FPadMenu.Hide;
    Exit;
  end;
  {$IF not Defined(ANDROID)}
  // a storage place (zip 682): its room made (cached copies giving way)
  // as StoreChooseDownload does, then there
  if AIndex <= High(FDownloadTargets) then
  begin
    FPadMenu.Hide;
    Keep := StreamCopyFile(Book);
    if (Keep = '') or not FileExists(Keep) then
      Keep := '';
    if StoreChooseDownload([FDownloadTargets[AIndex]], StreamBookSize(Book), Keep, Folder, Why) then
    begin
      DebugLog('download: Download to ' + FDownloadTargets[AIndex].Name + ' - ' + Folder);
      DownloadBookTo(Book, Folder);
    end
    else
      Say('No room for this book', Format('%s has no room for it now: %s.', [FDownloadTargets[AIndex].Name,
        Why]));
    Exit;
  end;
  {$ENDIF}
  Folder := FDownloadPlaces[AIndex];
  if not SameText(FDownloadTo, Folder) then
  begin
    FDownloadTo := Folder;
    SaveSettings;
  end;
  DebugLog('download: Download to ' + DownloadPlaceName(Folder) + ' - ' + Folder);
  FPadMenu.Hide;
  DownloadBookTo(Book, Folder);
end;

function TfrmMain.InOwnFolder(const AName: string; const AFolders: TArray<string>): Boolean;
var
  F, Name, Dir: string;
begin
  Result := False;
  if (AName = '') or IsBookAddress(AName) then
    Exit;
  Name := ExpandFileName(AName);
  for F in AFolders do
  begin
    if F = '' then
      Continue;
    Dir := IncludeTrailingPathDelimiter(ExpandFileName(F));
    if SameText(Copy(Name, 1, Length(Dir)), Dir) then
      Exit(True);
  end;
end;

procedure TfrmMain.miClearRecentClick(Sender: TObject);
begin
  // the open book stays (it is put back when the reader closes)
  FRecent := nil;
  BuildRecentMenu;
end;

procedure TfrmMain.miExitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.BuildFindBar;
var
  B: TButton;
begin
  layFind := TLayout.Create(Self);
  layFind.Parent := Self;
  layFind.Align := TAlignLayout.Top;
  layFind.Position.Y := layTop.Position.Y + layTop.Height + 1;   // under the tool bar
  layFind.Height := 36;
  layFind.Visible := False;
  edFind := TEdit.Create(Self);
  edFind.Parent := layFind;
  edFind.Align := TAlignLayout.Left;
  edFind.Width := 320;
  edFind.Margins.Rect := RectF(8, 5, 4, 5);
  edFind.TextPrompt := 'Find in the book';
  edFind.OnKeyDown := edFindKeyDown;
  B := AddTextButton('<', 'Previous match (Shift+F3, Shift+Enter)', miFindPreviousClick);
  B.Parent := layFind;
  B.Position.X := 100000;
  B := AddTextButton('>', 'Next match (F3, Enter)', miFindNextClick);
  B.Parent := layFind;
  B.Position.X := 100000;
  lblFind := TLabel.Create(Self);
  lblFind.Parent := layFind;
  lblFind.Align := TAlignLayout.Left;
  lblFind.Position.X := 100000;
  lblFind.Width := 180;
  lblFind.Margins.Left := 8;
  B := AddTextButton('X', 'Close (Esc)', btnFindCloseClick);
  B.Parent := layFind;
  B.Align := TAlignLayout.Right;
end;

procedure TfrmMain.miFindClick(Sender: TObject);
begin
  // finding is in the open book: back to its page first
  if LibraryShowing then
  begin
    if EpubUnum1.Book = nil then
      Exit;
    HideLibrary;
  end;
  layFind.Visible := True;
  edFind.SetFocus;
  edFind.SelectAll;
end;

procedure TfrmMain.miFindNextClick(Sender: TObject);
begin
  if Trim(edFind.Text) = '' then
    miFindClick(nil)
  else
    FindStep(1);
end;

procedure TfrmMain.miFindPreviousClick(Sender: TObject);
begin
  if Trim(edFind.Text) = '' then
    miFindClick(nil)
  else
    FindStep(-1);
end;

procedure TfrmMain.btnFindCloseClick(Sender: TObject);
begin
  layFind.Visible := False;
  View1.SetFocus;
end;

procedure TfrmMain.edFindKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  if Key = vkReturn then
  begin
    if ssShift in Shift then
      FindStep(-1)
    else
      FindStep(1);
    Key := 0;
  end
  else if Key = vkEscape then
  begin
    btnFindCloseClick(nil);
    Key := 0;
  end;
end;

procedure TfrmMain.FindAll(const AQuery: string);
var
  B: TEpubBook;
  Parts: TArray<string>;
  Keys: TArray<string>;
  I, J, N: Integer;
  Ok: Boolean;
  W: string;
begin
  FFindQuery := AQuery;
  FFindHits := nil;
  FFindIndex := -1;
  B := EpubUnum1.Book;
  Parts := Trim(AQuery).Split([' '], TStringSplitOptions.ExcludeEmpty);
  Keys := nil;
  for I := 0 to High(Parts) do
    if FindKey(Parts[I]) <> '' then
      Keys := Keys + [FindKey(Parts[I])];
  FFindLength := Length(Keys);
  if (B = nil) or (FFindLength = 0) then
    Exit;
  N := B.WordCount;
  for I := 0 to N - FFindLength do
  begin
    if B.Words[I].Role = ewrNav then
      Continue;   // the contents page
    Ok := True;
    for J := 0 to FFindLength - 1 do
    begin
      W := FindKey(B.Words[I + J].Text);
      // the last word may be the start of one ('Vim' finds 'Vimes')
      if (J < FFindLength - 1) and (W <> Keys[J]) or
        (J = FFindLength - 1) and not W.StartsWith(Keys[J]) then
      begin
        Ok := False;
        Break;
      end;
    end;
    if Ok then
      FFindHits := FFindHits + [I];
  end;
end;

procedure TfrmMain.FindStep(ADirection: Integer);
var
  B: TEpubBook;
  From, I, W, C: Integer;
begin
  B := EpubUnum1.Book;
  if B = nil then
    Exit;
  layFind.Visible := True;
  if edFind.Text <> FFindQuery then
    FindAll(edFind.Text);
  if Length(FFindHits) = 0 then
  begin
    lblFind.Text := 'Not found';
    Exit;
  end;
  // from the match shown, else from the place being read
  if FFindIndex >= 0 then
    FFindIndex := (FFindIndex + ADirection + Length(FFindHits)) mod Length(FFindHits)
  else
  begin
    From := Max(ReadingWord, 0);
    FFindIndex := -1;
    if ADirection > 0 then
    begin
      for I := 0 to High(FFindHits) do
        if FFindHits[I] > From then
        begin
          FFindIndex := I;
          Break;
        end;
      if FFindIndex < 0 then
        FFindIndex := 0;   // round to the start
    end
    else
    begin
      for I := High(FFindHits) downto 0 do
        if FFindHits[I] < From then
        begin
          FFindIndex := I;
          Break;
        end;
      if FFindIndex < 0 then
        FFindIndex := High(FFindHits);
    end;
  end;
  lblFind.Text := Format('%d of %d', [FFindIndex + 1, Length(FFindHits)]);
  // show it lit; Play starts there
  W := FFindHits[FFindIndex];
  StopPlaying;
  FLearnFirst := -1;
  if B.Words[W].Document <> View1.Document then
    View1.ShowDocument(B.Words[W].Document);
  View1.HighlightUnit(-1, -1);
  View1.Highlight(W, W + FFindLength - 1);
  View1.ScrollToWord(W, True);
  SyncToc(W);
  C := ClipOfWord(W);
  if C < 0 then
    C := ClipFromWord(W);
  if C >= 0 then
  begin
    FClip := C;
    FSeekClip := C;
  end;
  UpdateControls;
end;

function TfrmMain.ReadingWord: Integer;
begin
  if FLearn and (FLearnFirst >= 0) then
    Result := FLearnFirst
  else
    Result := CurrentWord;
end;

function TfrmMain.RecentIndex(const AFileName: string): Integer;
begin
  // uReaderSettings (zip 420)
  Result := RecentIndexOf(FRecent, AFileName);
end;

procedure TfrmMain.RememberBook;
var
  R: TRecentBook;
  I: Integer;
begin
  if (FBookFile = '') or (EpubUnum1.Book = nil) then
    Exit;
  R := Default(TRecentBook);
  R.FileName := FBookFile;
  R.Title := EpubUnum1.Book.Title;
  SetBookMeta(R, EpubUnum1.Book);
  // its identity learnt now (zip 531 - a book opened from before): its
  // page layouts kept by it from here on, as its renamed files
  if EpubUnum1.Book.LayoutCache <> '' then
    EpubUnum1.Book.LayoutCache := ChangeFileExt(BookIndexFile(BookStableName(EpubUnum1.FileName)), '');
  R.Word := ReadingWord;
  R.Doc := -1;
  R.DocWord := -1;
  if (R.Word >= 0) and (R.Word < EpubUnum1.Book.WordCount) then
  begin
    R.Doc := EpubUnum1.Book.Words[R.Word].Document;
    if (R.Doc >= 0) and (R.Doc <= High(EpubUnum1.Book.Documents)) then
      R.DocWord := R.Word - EpubUnum1.Book.Documents[R.Doc].FirstWord
    else
      R.Doc := -1;
  end;
  I := RecentIndex(FBookFile);
  if I >= 0 then
  begin
    // its use (zip 397) stays with it
    R.Opens := FRecent[I].Opens;
    R.LastOpen := FRecent[I].LastOpen;
    Delete(FRecent, I, 1);
  end;
  Insert(R, FRecent, 0);
  BuildRecentMenu;
end;

function TfrmMain.LayoutBlocks: Integer;
begin
  if View1.Layout <> nil then
    Result := View1.Layout.BlockCount
  else
    Result := 0;
end;

procedure TfrmMain.RestoreWord(AWord: Integer);
var
  B: TEpubBook;
  C: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (AWord < 0) or (AWord >= B.WordCount) then
    Exit;
  C := ClipOfWord(AWord);
  if C < 0 then
    C := ClipFromWord(AWord);
  if (C >= 0) and (B.Clips[C].Document = B.Words[AWord].Document) then
    GoClip(C)   // highlighted, and Play starts there
  else
  begin
    DebugLog(Format('restore word %d (document %d): laying out', [AWord, B.Words[AWord].Document]));
    View1.ShowDocument(B.Words[AWord].Document);
    View1.ScrollToWord(AWord, True);
    DebugLog(Format('restore word %d: shown (%d blocks, %d laid out)', [AWord, LayoutBlocks, View1.LaidOutBlocks]));
    SyncToc(AWord);
    UpdateControls;
  end;
end;

function TfrmMain.CurrentSettings: TReaderSettings;
begin
  Result := Default(TReaderSettings);
  Result.Dark := FDark;
  Result.HideUnavailable := FHideUnavailable;
  Result.LibColumns := FLibColumns;
  Result.LibPlain := FLibPlain;
  Result.ReadFont := FReadFont;
  Result.Debug := FDebug;
  Result.TextSize := View1.FontSize;
  Result.Speed := FPendingSpeed;
  Result.LibrarySort := FLibrarySort;
  Result.HighUnit := FHighUnit;
  Result.HighTrailing := FHighTrailing;
  Result.HighWord := FHighWord;
  Result.PlayBackground := FPlayBackground;
  Result.RemotePressesOff := not FRemotePresses;
  Result.LinkId := FLinkId;
  Result.LinkTokens := FLinkTokens;
  Result.LinkNames := FLinkNames;
  Result.LinkHosts := FLinkHosts;
  Result.SiteKey := FSiteKey;
  Result.SiteClaimed := FSiteClaimed;
  Result.SiteTokens := FSiteTokens;
  Result.BedBook := FBedBook;
  Result.BedMarks := FBedMarks;
  Result.ManagerHost := FManagerHost;
  Result.ChosenLibrary := FLibraryChoice;
  Result.DownloadTo := FDownloadTo;
  Result.StoreMB := FStoreMB;
  Result.BooksTrees := FBooksTrees;
  Result.StreamSeen := FStreamSeen;
  Result.Downloads := FDownloads;
  Result.Storage := FStorePlaces;
  Result.BooksFolder := FBooksFolder;
  Result.Seen := FSeen;
  Result.Recent := FRecent;
end;

procedure TfrmMain.LoadSettings;
var
  S: TReaderSettings;
  Sort: TLibrarySort;
  I: Integer;
begin
  FBooksFolder := BooksFolderDefault;
  // On until turned off (zip 509) - also with no settings file yet
  FRemotePresses := True;
  // dark until turned off (zip 653, the owner: "To start with the default
  // should be Dark Mode") - a settings file's "dark" says otherwise
  FDark := True;
  // what is read goes over what the form has (uReaderSettings, zip 420);
  // no file, or not a JSON object: nothing more (as before)
  S := CurrentSettings;
  if not ReadReaderSettings(SettingsFile, S) then
  begin
    // no file yet (a first start): the defaults APPLIED - 653 set FDark
    // and left here before ApplyTheme, so the panels were dark and the
    // page and the words light (the owner's Steam Deck, 2026-12-05 00:09:
    // "Defaulting to Dark mode didn't work properly")
    ApplyTheme;
    miDark.IsChecked := FDark;
    Exit;
  end;
  FDark := S.Dark;
  FHideUnavailable := S.HideUnavailable;
  FLibColumns := S.LibColumns;
  FLibPlain := S.LibPlain;
  // the page's font (zip 598) - EPUBREADER_FONT, when set, is a test's
  // and wins for this run
  FReadFont := S.ReadFont;
  if (GetEnvironmentVariable('EPUBREADER_FONT') = '') and (View1.FontFamily <> FReadFont) then
  begin
    View1.FontFamily := FReadFont;
    if FReadFont <> '' then
      DebugLog('font: ' + FReadFont + ' (Settings'' Font)');
  end;
  FDebug := S.Debug;
  FBooksTrees := S.BooksTrees;
  FLinkId := S.LinkId;
  FLinkTokens := S.LinkTokens;
  FLinkNames := S.LinkNames;
  // token=name lines of a build before: token=id (zip 697)
  PairingsById(S.LinkIds);
  FLinkHosts := S.LinkHosts;
  FSiteKey := S.SiteKey;
  FSiteClaimed := S.SiteClaimed;
  FSiteTokens := S.SiteTokens;
  FBedBook := S.BedBook;
  FBedMarks := S.BedMarks;
  FManagerHost := S.ManagerHost;
  FLibraryChoice := S.ChosenLibrary;
  FDownloadTo := S.DownloadTo;
  FStoreMB := S.StoreMB;
  FStreamSeen := S.StreamSeen;
  FDownloads := S.Downloads;
  FStorePlaces := S.Storage;
  FLibrarySort := S.LibrarySort;
  FHighUnit := S.HighUnit;
  FHighTrailing := S.HighTrailing;
  FHighWord := S.HighWord;
  FPlayBackground := S.PlayBackground;
  FRemotePresses := not S.RemotePressesOff;
  FBooksFolder := S.BooksFolder;
  if S.TextSizeRead then
    View1.FontSize := S.TextSize;
  if S.SpeedRead then
    tbSpeed.Value := EnsureRange(S.Speed, SPEED_MIN, SPEED_MAX);
  FSeen := S.Seen;
  FRecent := S.Recent;
  // the identities kept (zip 531): BookKey knows them from the start
  for I := 0 to High(FRecent) do
    LearnBookId(FRecent[I].FileName, FRecent[I].Id, False);
  ApplyTheme;
  miDark.IsChecked := FDark;
  for Sort := Low(TLibrarySort) to High(TLibrarySort) do
    if miSort[Sort] <> nil then
      miSort[Sort].IsChecked := Sort = FLibrarySort;
  CheckHighlightMenu;
  miNotes.Visible := FDebug;
  BuildRecentMenu;   // recreates the OS menu
end;

procedure TfrmMain.SaveSettings;
begin
  // uReaderSettings (zip 420)
  WriteReaderSettings(SettingsFile, CurrentSettings);
  // the storage places as the offers' thread reads them (zip 677)
  PublishStoreTargets;
end;

function TfrmMain.StoreTargets: TArray<TStoreTarget>;
var
  I: Integer;
  T: TStoreTarget;
  {$IF not Defined(ANDROID) and not Defined(IOS)}
  F, Own: string;
  {$ENDIF}
begin
  // this device's own always among them
  FStorePlaces := StorePlacesMerged(FStorePlaces, nil);
  Result := nil;
  for I := 0 to High(FStorePlaces) do
  begin
    T := Default(TStoreTarget);
    T.Name := StorePlaceName(I);
    T.Root := FStorePlaces[I].Place;
    T.Books := StorePlaceBooks(FStorePlaces[I].Place, FBooksFolder);
    T.Cache := StorePlaceCache(FStorePlaces[I].Place, StreamCacheFolder);
    T.Used := FStorePlaces[I].Used;
    T.DownloadsMB := FStorePlaces[I].DownloadsMB;
    T.CacheMB := FStorePlaces[I].CacheMB;
    T.Files := nil;
    {$IF not Defined(ANDROID) and not Defined(IOS)}
    // a desktop's own Books folder: only what Download book wrote counts
    if FStorePlaces[I].Place = '' then
    begin
      Own := IncludeTrailingPathDelimiter(ExpandFileName(FBooksFolder));
      T.Listed := True;
      for F in FDownloads do
        if SameText(Copy(ExpandFileName(F), 1, Length(Own)), Own) then
          T.Files := T.Files + [F];
    end;
    {$ENDIF}
    Result := Result + [T];
  end;
end;

function TfrmMain.EmptyLibraryMove: Boolean;
var
  Shown, Target, T: string;
  Info: TWebLibraryInfo;
begin
  Result := False;
  if FLibraryPending or FOpening or (TThread.GetTickCount64 - FStartedAt < LIB_LOOK_MS) then
    Exit;
  Shown := ShownLibrary;
  // Public, or another web library: the last place to go - stays
  if WebLibraryInfo(Shown, Info) then
    Exit;
  if Shown = LIBRARY_BOOKMANAGER then
  begin
    // a paired BookManager's list on its way: not empty yet
    for T in FBooksTrees do
      if IsStreamName(T) and not IsWebName(T) and StreamListing(T) then
        Exit;
    Target := LIBRARY_PUBLIC;
  end
  else if BookManagerUp then
    Target := LIBRARY_BOOKMANAGER
  else
    Target := LIBRARY_PUBLIC;
  DebugLog(Format('library: %s has no books to show - %s shown instead', [LibraryName(Shown),
    LibraryName(Target)]));
  FLibraryChoice := Target;
  SaveSettings;
  if Target = LIBRARY_PUBLIC then
    WebLook(True);
  // after this drawing (DrawLibrary is under way)
  TThread.ForceQueue(nil,
    procedure
    begin
      if LibraryShowing and not FOpening then
        ShowLibrary;
    end);
  Result := True;
end;

function TfrmMain.MovableFile(const ABook: string): string;
var
  Why: string;
begin
  Result := '';
  if (ABook = '') or IsStreamName(ABook) or ((FMoveFrame <> nil) and FMoveFrame.Active) then
    Exit;
  // the open book too (zip 686 - the owner 14:35, the large first cover:
  // "Forward the Foundation is on D: No option to move here"): it is
  // closed first, its place kept (MoveToChosen)
  Result := DeviceCopyFile(ABook, Why);
  if (Result <> '') and not FileExists(Result) then
    Result := '';
end;

function TfrmMain.MoveTargetsFor(const AFolder: string; ASize: Int64): TArray<TStoreTarget>;
var
  T: TStoreTarget;
  Free_: Int64;
  Why: string;
begin
  Result := nil;
  for T in StoreTargets do
    if not SameFileName(ExcludeTrailingPathDelimiter(ExpandFileName(T.Books)),
      ExcludeTrailingPathDelimiter(ExpandFileName(AFolder))) and StorePlaceFits(T, ASize, '', Free_, Why) then
      Result := Result + [T];
end;

procedure TfrmMain.ShowMoveTo;
var
  Items: TArray<TPadMenuItem>;
  T: TStoreTarget;
  Size, Free_: Int64;
  Why, Title: string;
  I: Integer;
begin
  FMoveBook := MenuBook;
  FMoveFile := MovableFile(FMoveBook);
  if FMoveFile = '' then
    Exit;
  Size := TFile.GetSize(FMoveFile);
  FMoveTargets := MoveTargetsFor(ExtractFileDir(FMoveFile), Size);
  Items := nil;
  for T in FMoveTargets do
  begin
    StorePlaceFits(T, Size, '', Free_, Why);
    if Why <> '' then
      Items := Items + [TPadMenu.Item(T.Name, Why)]
    else
      Items := Items + [TPadMenu.Item(T.Name, StoreText(Free_) + ' free')];
  end;
  Items := Items + [TPadMenu.Item('Back')];
  Title := ChangeFileExt(BookFileName(FMoveBook), '');
  I := RecentIndexOf(FRecent, FMoveBook);
  if (I >= 0) and (FRecent[I].Title <> '') then
    Title := FRecent[I].Title;
  FMenuMode := MODE_MOVE_TO;
  PadMenuColors;
  FPadMenu.Show('Move to', Items, 0, Format('%s - %s, on %s now', [Title, StoreText(Size),
    DownloadPlaceName(ExtractFileDir(FMoveFile))]));
end;

procedure TfrmMain.MoveToChosen(AIndex: Integer);
var
  Folder, Why, Src, Target, Name, Title: string;
  K, I: Integer;
  Size: Int64;
begin
  if (AIndex < 0) or (AIndex > High(FMoveTargets)) then
  begin
    // Back
    ShowPadMenu;
    SelectMain(MENU_MOVE);
    Exit;
  end;
  FPadMenu.Hide;
  Src := FMoveFile;
  if (Src = '') or not FileExists(Src) then
    Exit;
  Size := TFile.GetSize(Src);
  // its room made there (its cached copies may give way) - as a download
  if not StoreChooseDownload([FMoveTargets[AIndex]], Size, '', Folder, Why) then
  begin
    Say('Not moved', Format('%s has no room for it now: %s.', [FMoveTargets[AIndex].Name, Why]));
    Exit;
  end;
  ForceDirectories(Folder);
  // its own name there; another book of that name: beside it
  Name := ExtractFileName(Src);
  Target := System.IOUtils.TPath.Combine(Folder, Name);
  K := 2;
  while FileExists(Target) do
  begin
    Target := System.IOUtils.TPath.Combine(Folder, Format('%s (%d)%s', [ChangeFileExt(Name, ''), K,
      ExtractFileExt(Name)]));
    Inc(K);
  end;
  Title := ChangeFileExt(BookFileName(FMoveBook), '');
  I := RecentIndexOf(FRecent, FMoveBook);
  if (I >= 0) and (FRecent[I].Title <> '') then
    Title := FRecent[I].Title;
  DebugLog(Format('move: %s (%s) - %s to %s', [Title, StoreText(Size), Src, Target]));
  // the open book: closed first, its place kept - its file is free to go
  // (Windows holds an open file); its cover opens it from the new place
  // (zip 686)
  if (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(FMoveBook, FBookFile) then
  begin
    DebugLog('move: ' + Title + ' is the open book - closed first, its place kept');
    RememberBook;
    CloseOpenBook;
  end;
  // its box: the bar, Cancel - the pad and the keys both (PadPress,
  // FormKeyDown)
  if FMoveFrame = nil then
  begin
    FMoveFrame := TProgressFrame.Create(Self);
    FMoveFrame.Parent := Self;
  end;
  ProgressColours(FMoveFrame);
  FMoveFrame.Start('Moving', Title + ' - to ' + FMoveTargets[AIndex].Name);
  FMoveFrame.ShowCancel('Cancel', '', MoveCancelClick);
  FMoveCancel := False;
  // copied in a thread: to <target>.part, checked whole, put in place,
  // then the old file deleted
  TThread.CreateAnonymousThread(
    procedure
    var
      FromS, ToS: TFileStream;
      Buf: TBytes;
      N: Integer;
      Done, Total: Int64;
      Part, Why_: string;
      Tick: UInt64;
    begin
      Part := Target + '.part';
      Why_ := '';
      Done := 0;
      Total := Size;
      try
        FromS := TFileStream.Create(Src, fmOpenRead or fmShareDenyWrite);
        try
          ToS := TFileStream.Create(Part, fmCreate);
          try
            SetLength(Buf, 1024 * 1024);
            Tick := TThread.GetTickCount64;
            repeat
              if FMoveCancel then
                raise Exception.Create('cancelled');
              N := FromS.Read(Buf[0], Length(Buf));
              if N > 0 then
              begin
                ToS.WriteBuffer(Buf[0], N);
                Inc(Done, N);
                if TThread.GetTickCount64 - Tick >= 200 then
                begin
                  Tick := TThread.GetTickCount64;
                  QueueMoveStep(Done, Total);
                end;
              end;
            until N <= 0;
          finally
            ToS.Free;
          end;
        finally
          FromS.Free;
        end;
        // whole: its size, and it ends as a ZIP does
        if (TFile.GetSize(Part) <> Total) or not LinkLooksWhole(Part) then
          raise Exception.Create('the copy is not whole');
        TFile.Move(Part, Target);
        // only now the old one goes
        if not System.SysUtils.DeleteFile(Src) then
        begin
          System.SysUtils.DeleteFile(Target);
          raise Exception.Create('the book could not be taken away where it was (in use?)');
        end;
      except
        on E: Exception do
        begin
          Why_ := E.Message;
          System.SysUtils.DeleteFile(Part);
        end;
      end;
      if Why_ = '' then
        QueueMoveDone(Src, Target, '')
      else
        QueueMoveDone(Src, '', Why_);
    end).Start;
end;

procedure TfrmMain.QueueMoveStep(ADone, ATotal: Int64);
var
  Done, Total: Int64;
begin
  Done := ADone;
  Total := ATotal;
  TThread.Queue(nil,
    procedure
    begin
      MoveStep(Done, Total);
    end);
end;

procedure TfrmMain.QueueMoveDone(const AFrom, ATo, AWhy: string);
var
  From_, To_, Why: string;
begin
  From_ := AFrom;
  To_ := ATo;
  Why := AWhy;
  TThread.Queue(nil,
    procedure
    begin
      MoveDone(From_, To_, Why);
    end);
end;

procedure TfrmMain.MoveStep(ADone, ATotal: Int64);
begin
  if (FMoveFrame = nil) or not FMoveFrame.Active or (ATotal <= 0) then
    Exit;
  FMoveFrame.Step(ADone * 100 / ATotal, Format('%d of %d MB', [ADone div (1024 * 1024), ATotal div (1024 * 1024)]));
end;

procedure TfrmMain.MoveDone(const AFrom, ATo, AWhy: string);
var
  I: Integer;
begin
  if FMoveFrame <> nil then
    FMoveFrame.Finish;
  if ATo = '' then
  begin
    DebugLog('move: ' + ExtractFileName(AFrom) + ' not moved - ' + AWhy);
    if AWhy <> 'cancelled' then
      Say('Not moved', Format('"%s" stays where it was: %s.', [ChangeFileExt(ExtractFileName(AFrom), ''), AWhy]));
    Exit;
  end;
  DebugLog('move: ' + ExtractFileName(AFrom) + ' is on ' + DownloadPlaceName(ExtractFileDir(ATo)) + ' now - ' + ATo);
  // the library's entry, its place in the book with it (its key is the
  // book's - the same name), and the downloads list follow the file
  for I := 0 to High(FRecent) do
    if SameFileName(ExpandFileName(FRecent[I].FileName), ExpandFileName(AFrom)) then
      FRecent[I].FileName := ATo;
  for I := 0 to High(FDownloads) do
    if SameFileName(ExpandFileName(FDownloads[I]), ExpandFileName(AFrom)) then
      FDownloads[I] := ExpandFileName(ATo);
  // a book Download book did not write but a place keeps: the reader's
  // from now on (Remove may take it away there)
  if not DownloadedHere(ATo) then
    FDownloads := FDownloads + [ExpandFileName(ATo)];
  SaveSettings;
  if LibraryShowing and not FOpening then
    ShowLibrary;
end;

procedure TfrmMain.MoveCancelClick(Sender: TObject);
begin
  FMoveCancel := True;
  DebugLog('move: Cancel');
end;

procedure TfrmMain.PublishStoreTargets;
begin
  if StreamCacheFolder = '' then
    Exit;
  StreamSetStoreTargets(StoreTargets);
end;

procedure TfrmMain.AppException(Sender: TObject; E: Exception);
begin
  DebugLogException(E, ExceptAddr);
  Application.ShowException(E);
end;

procedure TfrmMain.FormShow(Sender: TObject);
{$IF Defined(ANDROID) or Defined(IOS)}
var
  SafeArea: IFMXWindowSafeAreaService;
{$ENDIF}
begin
  if FScreenLogged then
    Exit;
  FScreenLogged := True;
  {$IF Defined(ANDROID) or Defined(IOS)}
  // the safe area as it is now (OnSafeAreaChanged tells of changes only)
  if TPlatformServices.Current.SupportsPlatformService(IFMXWindowSafeAreaService, SafeArea) then
    FormSafeAreaChanged(Self, SafeArea.GetSafeAreaInsets(Self));
  {$ENDIF}
  // once the window is on its display (big-screen work, 2026-11-17: the
  // numbers from every machine first)
  TThread.ForceQueue(nil,
    procedure
    begin
      DebugLog(SteamScreenText(Self));
    end);
end;

{ The name BookManager lists this reader by (the link, a streaming
  reader's X-Link-Client): the phone's or the iPad's (PhoneName); a
  desktop's computer name (zip 487 - PhoneName is '' there).
  @returns(the name; '' = none known) }
function ReaderLinkName: string;
begin
  Result := PhoneName;
  {$IF not (Defined(ANDROID) or Defined(IOS))}
  Result := GetEnvironmentVariable('COMPUTERNAME');
  if Result = '' then
    Result := GetEnvironmentVariable('HOSTNAME');
  if Result = '' then
    Result := 'Computer';
  {$ENDIF}
end;

procedure TfrmMain.FormCreate(Sender: TObject);
var
  Line: string;
  OK: Boolean;
  {$IF Defined(ANDROID) or Defined(IOS)}
  AppEvents: IFMXApplicationEventService;
  { (zip 483: the library's entries looked through for books of its own) }
  I: Integer;
  {$ENDIF}
  {$IFDEF ANDROID}
  Old: string;
  {$ENDIF}
begin
  // (the move of EpubReader's folders of before into the shared ones,
  // and its marker EpubUnum-moved-EpubReader.txt, are gone: obsolete -
  // owner, zip 342)
  // the debug log: next to the settings, started afresh at every run
  DebugLogOpen(ChangeFileExt(SettingsFile, '-debug.log'));
  // the books of the books folders are read from the file Android opened
  // (uBookImport; zip 347 - set here since 349); a book streamed from
  // BookManager by blocks over the link, anywhere (zip 392)
  EpubStreamOpener := OpenBookStream;
  // the name BookManager lists this reader under while it streams (as the
  // link's: zip 424)
  StreamClientName := ReaderLinkName;
  if (StreamClientName = '') and TouchBuild then
    StreamClientName := 'Android phone';
  // a crash in a library (Steam Deck, 2026-11-17): logged with where it was
  Application.OnException := AppException;
  OnShow := FormShow;
  {$IF Defined(ANDROID) or Defined(IOS)}
  // clear of the status and navigation bars (Android 15 on draws the
  // window under them)
  OnSafeAreaChanged := FormSafeAreaChanged;
  {$ENDIF}
  OnActivate := FormActivated;
  OnDeactivate := FormDeactivated;
  FRedraw := TWindowRedraw.Create(Self);
  // Steam's overlay is drawn into the window's own frames: one whenever
  // it has something to show (uSteam)
  SteamOverlayFollow(Self);
  // Steam's Exit Game ends the program with SIGTERM: the place is saved
  // first (owner)
  if QuitSignalInstall(QuitSignalled) then
    DebugLog('SIGTERM / SIGINT / SIGHUP: the place is saved before the program ends');
  Line := QuitSignalLast(ChangeFileExt(SettingsFile, '-ended.txt'));
  if Line <> '' then
    DebugLog(Line);
  // Steam (started in the .dpr, before the log was open)
  DebugLog(SteamText);
  for Line in SteamNotes do
    DebugLog(Line);
  // macOS, Big Picture: the window covers the display before it is first
  // shown - never seen as a window, no animation (zip 618; the owner,
  // 2026-12-03 21:45: "Mac still goes windowed before full screen").
  // tmPadTimer's looks then find it full screen.
  // (in $IFDEF, not only PAD_FULL_AGAIN: elsewhere the block is never
  // compiled and E was a hint - zip 634)
  {$IFDEF MACOS}
  if PAD_FULL_AGAIN and SteamBigPicture then
    try
      DebugLog('Big Picture: ' + MacCoverAtStart(Self));
    except
      on E: Exception do
        DebugLog('Big Picture: the window not covered at the start - ' + E.ClassName + ': ' + E.Message);
    end;
  {$ENDIF}
  FFindIndex := -1;
  FLearnFirst := -1;
  FLearnLast := -1;
  FClip := -1;
  FSeekClip := -1;
  FUnitDoc := -1;
  FHiUnit := -1;
  // a new install reads with the sentence lit, all of it, the word over
  // it in its own colour (owner 2026-11-28 21:02: "the default reading
  // mode for new installs Highlight = Sentence + Highlight Type = All +
  // Highlight Word = On"); EpubReader.json's "highlight" (always written)
  // keeps an install's own choice
  FHighUnit := huSentence;
  FHighTrailing := False;
  FHighWord := True;
  lbToc.OnApplyStyleLookup := TocApplyStyle;
  // how far through the book, under the text
  View1.ShowProgress := True;
  // scrolled on past a document's end: the next one (set here, not in the
  // form file: the IDE's form loads with an older package too)
  View1.OnEdge := View1Edge;
  // the wheel moves the page only while the reading is paused (zip 609)
  View1.OnMouseWheel := View1MouseWheel;
  // (zip 605 made the mouse's right button on a page the pad's B; taken
  // out again in zip 606 - the owner: "stray clicks can mess things up so
  // the clicks are only for menus". View1MouseDown went in zip 634.)
  // EPUBREADER_FONT=<family>: the text in that font family instead of
  // Skia's default (testing font lookup speed on Linux, 2026-11-16)
  if GetEnvironmentVariable('EPUBREADER_FONT') <> '' then
  begin
    View1.FontFamily := GetEnvironmentVariable('EPUBREADER_FONT');
    DebugLog('font: ' + View1.FontFamily + ' (EPUBREADER_FONT)');
  end;
  BuildToolBar;
  if not TouchBuild then
    BuildLibraryBar;
  BuildFindBar;
  BuildMenu;
  BuildLibrary;
  StartSound;
  {$IF Defined(ANDROID) or Defined(IOS)}
  // leaving an app does not end it there: back in front, the library is
  // read again (books copied in over USB; iOS: with Files or Finder)
  if TPlatformServices.Current.SupportsPlatformService(IFMXApplicationEventService, AppEvents) then
    AppEvents.SetApplicationEventHandler(AppEvent);
  {$ENDIF}
  DebugLog('FMX canvas in use: ' + FmxCanvasClassName);
  // Linux only: fontconfig's (macOS and Windows find their fonts without it)
  {$IFDEF LINUX}
  LogFontProbe;
  {$ENDIF}
  // a new name every run (Random without Randomize gave the same one, so
  // two readers shared - and deleted - one folder)
  FAudioFolder := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetTempPath,
    'EpubReader-' + System.IOUtils.TPath.GetGUIDFileName);
  {$IFDEF ANDROID}
  // An app there is ended by the system, not closed: FormClose never
  // emptied the folders of earlier runs (a 900 MB copy of a book's audio
  // each, 2026-11-25). One reader runs at a time there, so all of them go.
  try
    for Old in TDirectory.GetDirectories(System.IOUtils.TPath.GetTempPath, 'EpubReader-*') do
    begin
      TDirectory.Delete(Old, True);
      DebugLog('audio: an earlier run''s copies deleted - ' + Old);
    end;
  except
    on E: Exception do
      DebugLog('audio: an earlier run''s copies not deleted - ' + E.Message);
  end;
  {$ENDIF}
  // which canvas FMX really draws the form with (GDI+, Direct2D, Skia ...)
  // and what the Wine / Proton units decided - stderr, as TSteamAPI's demos
  {$IFDEF POSIX}
  WriteLn(ErrOutput, 'FMX canvas in use: ', FmxCanvasClassName);
  {$ENDIF}
  if FmxWineCanvasNote <> '' then
    Caption := Caption + ' [' + FmxWineCanvasName + ']';
  // in the system's "Open with" list (this user; nothing when already so)
  try
    FOpenWithNote := RegisterOpenWith;
  except
    // the reader works without it
    FOpenWithNote := '';
  end;
  // dark mode, text size, speed, the recent books and their positions
  LoadSettings;
  // the books folder there from the start (Open a book lists it); where
  // it cannot be made (a program folder the user cannot write to), the
  // one in Documents
  OK := False;
  try
    OK := ForceDirectories(FBooksFolder);
  except
    on E: Exception do
      DebugLog('books folder: ' + E.Message);
  end;
  if not OK then
  begin
    DebugLog('books folder: ' + FBooksFolder + ' could not be made - the one in Documents instead');
    FBooksFolder := EpubUnumFolder(EU_BOOKS);
    try
      ForceDirectories(FBooksFolder);
    except
      // listed as empty
    end;
  end;
  DebugLog('books folder: ' + FBooksFolder);
  // a Steam Deck: text at least SIZE_MIN_DECK (a smaller size kept from
  // before is raised; the pad's menu can make it larger)
  if SteamOnDeck and (View1.FontSize < SIZE_MIN_DECK) then
  begin
    DebugLog(Format('Steam Deck: text size %d raised to %d (Steam''s least there)', [Round(View1.FontSize),
      SIZE_MIN_DECK]));
    View1.FontSize := SIZE_MIN_DECK;
  end;
  // a TV (zip 381; owner 2026-11-27: "The player buttons don't make much
  // sense on TV so hide them ... TV also needs TV Remote to control it"):
  // THE PAGE TAKES NO KEYS OF ITS OWN, anywhere, since zip 579 (a TV
  // since zip 385): the view, when it had the focus, took Up / Down
  // before the form saw them - so they scrolled the book behind an open
  // menu (the owner 2026-12-03: "When in a menu the up/down/left/right
  // keys should control the menu") and never reached the reader's own
  // handling. FormKeyDown has them all now (PageKeys below it)
  View1.CanFocus := False;
  // the remote is the pad, the page read from across the room
  FTV := TouchBuild and IsTelevision;
  if FTV then
  begin
    TvKeyMappings;
    OnKeyUp := FormKeyUp;
    // the page takes no keys of its own: it scrolled behind the menu
    // with the D-pad (owner, 11:36: "When in a menu up/down scroll the
    // paused book in the background") - TvKey scrolls it on the page
    View1.CanFocus := False;
    DebugLog('tv: ' + PhoneName + ' - the remote drives it (D-pad, OK, Menu, Play / Pause, Back), ' +
      'no bar of buttons');
    if View1.FontSize < SIZE_MIN_DECK then
    begin
      DebugLog(Format('tv: text size %d raised to %d', [Round(View1.FontSize), SIZE_MIN_DECK]));
      View1.FontSize := SIZE_MIN_DECK;
    end;
  end;
  // where books could be kept (the TV's storage is small; a USB drive set
  // up as portable storage is one more folder here)
  LogStorage;
  // what the books take on the device, made to fit its size (zip 397) -
  // before the preparation, which stops when it is full
  FStoreUsed := -1;
  TrimStore('start');
  // a phone or a TV: the library's books prepared in the background, so
  // that a first open is the fast one too (zip 390)
  if TouchBuild then
    StartPrep;
  // a TV: BookManager's books streamed (zip 392); an iPhone / iPad too,
  // from the address typed (zip 409); an Android phone / tablet too since
  // zip 480 (owner 2026-11-29 21:50: "Stream, like the iPad")
  {$IF Defined(IOS) or Defined(ANDROID)}
  // none chosen yet and books of its own (a reader from before zip 483):
  // Downloaded, kept - else those books would be hidden behind BookManager
  // or Public (a new install still sees Public's at once)
  if FLibraryChoice = '' then
    for I := 0 to High(FRecent) do
      if not IsStreamName(FRecent[I].FileName) then
      begin
        FLibraryChoice := LIBRARY_DOWNLOADED;
        SaveSettings;
        DebugLog('library: none chosen yet, books of this device''s own - Downloaded shown');
        Break;
      end;
  StartStreaming;
  // the web library shown (Public for a reader not paired): its list
  // asked for now (zip 471; Android zip 480)
  WebLook(True);
  {$ELSE}
  // a desktop (zip 484): the web library shown (Select library > Public)
  // asked for its list; the copies of its books played kept in the cache,
  // as on a phone - and since zip 487 BookManager's books streamed too
  // (its finder shares UDP 47820 with a BookManager on this computer:
  // TLinkFinder binds it with ReuseSocket)
  StreamCacheFolder := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetCachePath, 'EpubUnum' + PathDelim +
    'Books');
  StartStreaming;
  WebLook(True);
  {$ENDIF}
  StartPad;
  // Big Picture: the pad and its menu do it all - no tool bar, no
  // contents panel (owner, 2026-11-18; the menu bar is left off already)
  // A phone or tablet (zip 321): the same, with a bar of six buttons at
  // the foot for what is used all the time; its Menu button is the way in.
  if MenuLayout then
  begin
    layTop.Visible := False;
    lbToc.Visible := False;
    Splitter1.Visible := False;
    // a TV: not even the bar - the remote's Menu is the way in (the bar
    // can come back, sliding in, if it is missed)
    if FTV then
      DebugLog('tv: no tool bar, contents panel or bar at the foot - the remote''s Menu has them')
    else if TouchBuild then
    begin
      BuildTouchBar;
      DebugLog('touch: no tool bar or contents panel - the bar at the foot, and its menu, have them');
    end
    else
      DebugLog('Big Picture: no tool bar or contents panel - the pad''s menu (Start, or Esc) has them');
  end;
  UpdateControls;
  DebugLog('window ready');
  // a book named on the command line (Open with), else the library: the
  // recent books' covers, the last one read large
  if ParamCount > 0 then
    OpenBook(ParamStr(1))
  else
    ShowLibrary;
end;

procedure TfrmMain.LogStorage;
var
  Folders: TArray<string>;
  I: Integer;
  Avail: Int64;
  What: string;
begin
  Folders := StorageFolders;
  if Length(Folders) = 0 then
  begin
    if TouchBuild then
      DebugLog('storage: no volumes known');
    Exit;
  end;
  for I := 0 to High(Folders) do
  begin
    // the first is the built-in storage (Android's primary)
    if I = 0 then
      What := 'built-in'
    else
      What := 'another volume';
    Avail := LinkFreeSpace(Folders[I]);
    if Avail >= 0 then
      DebugLog(Format('storage %d (%s): %s - %.2f GB free', [I + 1, What, Folders[I], Avail / (1024.0 * 1024 * 1024)]))
    else
      DebugLog(Format('storage %d (%s): %s - free space not known', [I + 1, What, Folders[I]]));
  end;
end;

procedure TfrmMain.QuitSignalled(ASignal: Integer);
begin
  // the next start says so too (the debug log starts afresh)
  if FPlaying then
    QuitSignalRecord(ChangeFileExt(SettingsFile, '-ended.txt'), ASignal, 'reading aloud')
  else
    QuitSignalRecord(ChangeFileExt(SettingsFile, '-ended.txt'), ASignal, '');
  DebugLog(Format('asked to end (%s - Steam''s Exit Game, or the system shutting down)',
    [QuitSignalName(ASignal)]));
  Close;
end;

procedure TfrmMain.StartPad;
var
  I: Integer;
  Folder, Manifest: string;
begin
  FCoverSel := -1;
  FPadMenu := TPadMenu.Create(Self, Self);
  FPadMenu.OnChoose := PadMenuChoose;
  FPadMenu.OnClose := PadMenuClose;
  FPadMenu.OnPointer := PadMenuPointer;
  // the mouse's right button and wheel in a menu (zip 607: never set in
  // the reader - a right click did nothing)
  FPadMenu.OnGesture := PadMenuGesture;
  if SteamBigPicture then
    FPadMenu.FontSize := 30
  else if FTV then
    // a TV's: Big Picture's list, read from the sofa (a 1080p TV box is
    // usually 960 x 540 at a scale of 2 - the log's display line says)
    FPadMenu.FontSize := 26
  else if TouchBuild then
    // a phone's: buttons, larger (owner, zip 345)
    FPadMenu.FontSize := 22
  else
    FPadMenu.FontSize := 20;
  // a TV: the pad's list, as Big Picture - nothing is tapped there
  FPadMenu.TouchStyle := TouchBuild and not FTV;
  FPad := TSteamPad.Create('Reader', PAD_ACTIONS, 'Scroll');
  // directions repeat while held (scrolling, lists)
  for I := PAD_UP to PAD_RIGHT do
    FPad.SetRepeat(I, True);
  if not SteamRunning then
  begin
    DebugLog(FPad.Start(''));
    Exit;
  end;
  // the manifest and its layouts written by the program (afresh when it
  // brings other ones), so nothing has to be deployed: into steaminput/
  // beside the program (on the Mac beside EpubReader.app, never inside
  // the signed bundle) - where the partner site's "Custom Configuration
  // (Bundled with Game)" can name it - else beside the settings (a
  // folder the user cannot write to)
  Manifest := '';
  Folder := System.IOUtils.TPath.Combine(ProgramFolder, 'steaminput');
  try
    Manifest := ReaderInputWrite(Folder);
  except
    on E: Exception do
      DebugLog('pad: ' + Folder + ' not writable (' + E.Message + '): the settings'' folder instead');
  end;
  if Manifest = '' then
  begin
    Folder := ExtractFilePath(SettingsFile) + 'steaminput';
    try
      Manifest := ReaderInputWrite(Folder);
    except
      on E: Exception do
        DebugLog('pad: the action manifest was not written to ' + Folder + ': ' + E.Message);
    end;
  end;
  if Manifest <> '' then
    DebugLog(FPad.Start(Manifest) + Format(' (layout revision %d)', [READER_INPUT_REVISION]));
  if not FPad.Started then
    Exit;
  tmPad := TTimer.Create(Self);
  tmPad.Interval := 16;
  tmPad.OnTimer := tmPadTimer;
  FPadTick := TThread.GetTickCount64;
  // (the Mac's full screen is first looked at PAD_FULL_FIRST_MS from now)
  FFullTick := FPadTick - PAD_FULL_MS + PAD_FULL_FIRST_MS;
  tmPad.Enabled := True;
end;

procedure TfrmMain.tmPadTimer(Sender: TObject);
var
  Presses: TSteamPadPresses;
  Y: Single;
  I: Integer;
  Now_: UInt64;
  Note: string;
begin
  Now_ := TThread.GetTickCount64;
  try
    FPad.Poll(Presses, Y);
    Note := FPad.TakeNote;
    if Note <> '' then
      DebugLog(Note);
    for I := 0 to High(Presses) do
      if Presses[I] then
      begin
        // the first press for a minute: the screen may be black
        FRedraw.UserInput;
        // the menu's foot names the pad's buttons again
        SetPadKeys(False);
        PadPress(I);
      end;
    // the Controls page follows the pad in hand: another pad used while it
    // is open - its picture, its name, its glyphs (zip 633)
    if (FControlsPad <> '') and (FMenuMode = MODE_CONTROLS) and FPadMenu.Showing and not FPadKeys and
      not FTV then
      ControlsFollowPad;
    // the right stick scrolls the page (up is positive)
    if (Abs(Y) > PAD_STICK_DEAD) and not FPadMenu.Showing and not LibraryShowing and
      (EpubUnum1.Book <> nil) then
      View1.ScrollBy(-Y * PAD_SCROLL_SPEED * (Now_ - FPadTick) / 1000);
    // macOS, Big Picture: the window made full screen once it is there -
    // its real state read from Cocoa (zip 596; EpubBuilder's zip 247)
    // ... and looked at for as long as it runs: out of full screen again
    // (zip 597), the tries anew
    if PAD_FULL_AGAIN and SteamBigPicture and (FFullTries >= PAD_FULL_TRIES) and
      (FFullRounds < PAD_FULL_ROUNDS) and (Now_ - FFullTick > PAD_FULL_MS) then
    begin
      FFullTick := Now_;
      if not MacIsFullScreen(Self) then
      begin
        Inc(FFullRounds);
        FFullTries := 0;
        DebugLog(Format('Big Picture: the window has left full screen (%d of %d) - asked for again',
          [FFullRounds, PAD_FULL_ROUNDS]));
        // at once, not PAD_FULL_MS on
        FFullTick := Now_ - PAD_FULL_MS;
      end;
    end;
    if PAD_FULL_AGAIN and SteamBigPicture and (FFullTries < PAD_FULL_TRIES) and
      (Now_ - FFullTick >= PAD_FULL_MS) then
    begin
      FFullTick := Now_;
      if MacIsFullScreen(Self) then
      begin
        if FFullTries > 0 then
          DebugLog(Format('Big Picture: the window is full screen (after %d of %d)', [FFullTries,
            PAD_FULL_TRIES]));
        FFullTries := PAD_FULL_TRIES;
      end
      else
      begin
        Inc(FFullTries);
        if FFullTries < PAD_FULL_TRIES then
          DebugLog(Format('Big Picture: the window is not full screen (%d of %d) - %s', [FFullTries,
            PAD_FULL_TRIES, MacMakeFullScreen(Self)]))
        else
          DebugLog(Format('Big Picture: macOS did not make the window full screen (%d of %d) - %s',
            [FFullTries, PAD_FULL_TRIES, MacCoverScreen(Self)]));
      end;
    end;
  except
    on E: Exception do
      DebugLog('pad: ' + E.ClassName + ': ' + E.Message);
  end;
  FPadTick := Now_;
end;

procedure TfrmMain.PadPress(AButton: Integer);
var
  Was, WasMode: Integer;
begin
  if not (AButton in [PAD_UP, PAD_DOWN, PAD_LEFT, PAD_RIGHT]) then
    DebugLog('pad: ' + PAD_ACTIONS[AButton]);
  // the cover chooser over everything: the pad moves its frame
  if (FCoverPick <> nil) and FCoverPick.Showing then
  begin
    case AButton of
      PAD_UP, PAD_LEFT: FCoverPick.Move(-1);
      PAD_DOWN, PAD_RIGHT: FCoverPick.Move(1);
      PAD_PLAY: FCoverPick.Choose;
      PAD_BACK, PAD_MENU: FCoverPick.Hide;
    end;
    Exit;
  end;
  // the download's box over the library (zip 678; the owner 2026-12-05
  // 14:00: "The dialog is not in the foreground, the dpad moved around the
  // library. This means there is no way to press Cancel with the DPad" -
  // zip 514 gave it the KEYS only, FormKeyDown; a pad's buttons came here
  // and went to the library under it): A is its Cancel, B / Menu hide it
  // (the download goes on, the bar at the foot shows it), nothing else
  // reaches what is under it
  if (FDownFrame <> nil) and FDownFrame.Active then
  begin
    case AButton of
      PAD_PLAY: FDownFrame.Cancel;
      PAD_BACK, PAD_MENU: DownDialogHide('its dialog hidden - the bar at the foot shows it');
    end;
    Exit;
  end;
  // the move's box (zip 685): any of A, B, Menu is its Cancel; nothing
  // reaches what is under it
  if (FMoveFrame <> nil) and FMoveFrame.Active then
  begin
    if AButton in [PAD_PLAY, PAD_BACK, PAD_MENU] then
      MoveCancelClick(nil);
    Exit;
  end;
  // "Opening book" and "Getting books" over the window: no button does
  // anything until they are done - as no key does (FormKeyDown; zip 678:
  // the pad's buttons went past them too)
  if ((FProgress <> nil) and FProgress.Active) or ScanFrameShowing then
    Exit;
  // Bedtime (zip 705, notes/ui-design.md 6b): on the page every button is
  // only a possible bookmark - the book plays on; Menu opens the menu,
  // where only a change of the mode leaves Bedtime
  if BedtimeOnPage then
  begin
    BedMark('pad: ' + PAD_ACTIONS[AButton]);
    if AButton = PAD_MENU then
      ShowPadMenu;
    Exit;
  end;
  // the menu first: it is over everything
  if FPadMenu.Showing then
  begin
    case AButton of
      PAD_UP, PAD_DOWN:
        begin
          if AButton = PAD_UP then
            FPadMenu.Move(-1)
          else
            FPadMenu.Move(1);
          if FRemoteHelp then
            RemoteHelpFollow;
        end;
      // left / right change the row's value and never the row (owner
      // 2026-11-27 21:40: "After you press Left/Right it moves to another
      // option. Only Up/Down should do that" - a menu made again over a
      // changed library went to the wrong row, zip 398): the row kept
      PAD_LEFT, PAD_RIGHT:
        begin
          Was := FPadMenu.Selected;
          WasMode := FMenuMode;
          if AButton = PAD_LEFT then
            PadMenuStep(-1)
          else
            PadMenuStep(1);
          if FPadMenu.Showing and (FMenuMode = WasMode) and (FPadMenu.Selected <> Was) then
          begin
            DebugLog(Format('menu: left / right on row %d had moved to row %d - put back', [Was,
              FPadMenu.Selected]));
            FPadMenu.Select(Was);
          end;
        end;
      PAD_PLAY: PadMenuChoose(FPadMenu, FPadMenu.Selected);
      PAD_BACK, PAD_MENU:
        // the contents or the controls: back to the menu, on their row;
        // the menu: closed
        if FMenuMode = MODE_CONTENTS then
        begin
          ShowPadMenu;
          SelectMain(MENU_CONTENTS);
        end
        else if FMenuMode = MODE_CONTROLS then
        begin
          RemoteHelpEnd;
          ShowPadMenu;
          SelectMain(MENU_CONTROLS);
        end
        else if FMenuMode = MODE_BOOKS then
        begin
          ShowPadMenu;
          SelectMain(MENU_OPEN);
        end
        // a books folder: the folders
        else if FMenuMode = MODE_FOLDER then
          ShowFoldersMenu
        // Select library: where it was opened from (zip 471)
        else if FMenuMode = MODE_LIBRARIES then
          LibraryChooserBack
        // a licence: its list; the list: About
        else if FMenuMode = MODE_LICENCE then
          ShowLicencesMenu(FLicence)
        else if FMenuMode = MODE_LICENCES then
          ShowAbout
        // the empty library's box stays (Android's Back leaves the app
        // there); Menu: the menu - Books folders, Exit ... (zip 524: its
        // own Choose a books folder and Exit rows went)
        else if FMenuMode = MODE_START then
        begin
          if AButton = PAD_MENU then
            ShowPadMenu;
        end
        // the link panel: Back is Cancel (the link ends, back to where
        // books come from)
        else if FMenuMode = MODE_LINK then
        begin
          // a BookManager's box: the list again (zip 675)
          if FLinkPairId <> '' then
          begin
            FLinkPairId := '';
            ShowLinkPanel;
          end
          else
            LinkCancel;
        end
        // the link site's panel (zip 638): Back is Cancel
        else if FMenuMode = MODE_SITE then
          SiteCancel('Back')
        // Sign out of the link site: Back is Keep
        else if FMenuMode = MODE_SIGN_OUT then
        begin
          ShowPadMenu;
          SelectMain(MENU_SIGN_OUT);
        end
        // Storage (zip 669): the Settings row; a place: Storage, on its
        // row; Clear the cache here: Keep
        else if FMenuMode = MODE_STORAGE then
        begin
          ShowPadMenu;
          SelectMain(MENU_STORE);
        end
        else if FMenuMode = MODE_STORE_PLACE then
          StorePlaceBack
        else if FMenuMode = MODE_STORE_OTHERS then
          ShowStoragePage(STORE_ROW_OTHERS)
        // Reading mode's list: the menu, on its row; Recall's: the modes
        // (zip 705)
        else if FMenuMode = MODE_READ_MODES then
        begin
          ShowPadMenu;
          SelectMain(MENU_LEARN);
        end
        else if FMenuMode = MODE_RECALL then
          ShowReadModes
        // Move to...: This book again, on its row (zip 685)
        else if FMenuMode = MODE_MOVE_TO then
        begin
          ShowPadMenu;
          SelectMain(MENU_MOVE);
        end
        else if FMenuMode = MODE_STORE_CLEAR then
          ShowStorePlace(FStorePlace, PLACE_ROW_CLEAR)
        // a submenu (zip 587): closed, the menu it was opened from is
        // there again - by Menu as by Back (zip 588, the owner's rule:
        // "Submenus should be stack-like - i.e. close one and the calling
        // menu is visible")
        else if (FMenuMode = MODE_MAIN) and (FSubRow > 0) then
          SubMenuBack
        else
        begin
          FPadMenu.Hide;
          OfferBooksIfEmpty;
        end;
      // Select / View = Select library since zip 580 (below): from a menu
      // too - its Back comes back to the main menu when that was open
      PAD_LIBRARY:
        ShowLibraryChooser;
    end;
    Exit;
  end;
  if LibraryShowing then
  begin
    case AButton of
      PAD_UP: MoveCover(0, -1);
      PAD_DOWN: MoveCover(0, 1);
      PAD_LEFT: MoveCover(-1, 0);
      PAD_RIGHT: MoveCover(1, 0);
      PAD_PLAY:
        if (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
          // (not CoverClick: that is the mouse's - zip 578)
          CoverChosen(FCoverImages[FCoverSel].Tag)
        else
          MoveCover(0, 0);
      // Back does nothing in the library since zip 576 (the owner: "Pressing
      // [B] in book takes you back to library. Pressing it again goes back
      // to book - this shouldn't happen as [A] opens the book"), nor does
      // Select / View since zip 577 ("disable those as well") - it is
      // Select library since zip 580
      PAD_LIBRARY:
        begin
          // (no menu was open: the chooser's Back just closes it)
          FMenuMode := MODE_LIBRARIES;
          ShowLibraryChooser;
        end;
      PAD_MENU: ShowPadMenu;
    end;
    Exit;
  end;
  // a TV's remote on the page (zip 498, owner 2026-11-30 12:17: "dpad
  // left/right/up/down moved page around a little but not word so it
  // immediately snapped back to current place again ... Check what TVOS
  // does"): as the Apple TV's - Up / Down the text and the reading with
  // it, Left / Right the sentence back / on (a book with no sound: the
  // page as before).
  // A GAME PAD THE SAME since zip 570 (the owner 2026-12-03 06:56: "When
  // in Big Picture the controls are a mess. The Joypad's DPad should be
  // able to step thru the audio with matching highlighting. Use the same
  // plan as TVOS does to start") - until then its D-pad scrolled and
  // paged the text and the reading stayed where it was. Only a pad and a
  // remote come here on a page: a window's keys are FormKeyDown's
  if (AButton in [PAD_UP, PAD_DOWN, PAD_LEFT, PAD_RIGHT]) and (EpubUnum1.Book <> nil) and
    (Length(EpubUnum1.Book.Clips) > 0) then
  begin
    case AButton of
      PAD_UP: TvMoveText(-1);
      PAD_DOWN: TvMoveText(1);
      PAD_LEFT, PAD_RIGHT:
        // nothing lit yet: the word in the middle of the page first
        if CurrentWord < 0 then
          TvMoveText(0)
        else if AButton = PAD_LEFT then
          btnPrevClipClick(nil)
        else
          btnNextClipClick(nil);
    end;
    Exit;
  end;
  case AButton of
    // a book with no sound is read as one that is paused (zip 610): the
    // same steps, the sentence lit - until then Up / Down moved the text a
    // little and Left / Right a page
    PAD_UP: TextMove(UNIT_PARAGRAPH, -1);
    PAD_DOWN: TextMove(UNIT_PARAGRAPH, 1);
    PAD_LEFT: TextMove(UNIT_SENTENCE, -1);
    PAD_RIGHT: TextMove(UNIT_SENTENCE, 1);
    PAD_PLAY: btnPlayClick(nil);
    // Back on a page: the library, as the Apple TV's (zip 570; a TV's own
    // Back is TvKey's)
    PAD_BACK:
      if not FTV then
        miLibraryClick(nil);
    PAD_AGAIN:
      if FLearn then
      begin
        // as the R key
        if FLearnFirst >= 0 then
          SayWords(FLearnFirst, FLearnLast)
        else
          LearnStep(1);
      end;
    PAD_DARK: btnDarkClick(nil);
    PAD_SENTENCE_PREV:
      if btnPrevClip.Enabled then
        btnPrevClipClick(nil);
    PAD_SENTENCE_NEXT:
      if btnNextClip.Enabled then
        btnNextClipClick(nil);
    PAD_CHAPTER_PREV:
      if btnPrev.Enabled then
        btnPrevClick(nil);
    PAD_CHAPTER_NEXT:
      if btnNext.Enabled then
        btnNextClick(nil);
    PAD_MENU: ShowPadMenu;
    // Select / View: WHICH library - Select library's rows over the page
    // (zip 580, the owner: "it may prove a nice way to select the library
    // to use (which already has a menu)"). A library chosen is shown;
    // Back closes the rows and the page is as it was. B is the way to the
    // library itself (zip 570)
    PAD_LIBRARY:
      begin
        FMenuMode := MODE_LIBRARIES;
        ShowLibraryChooser;
      end;
  end;
end;

function TfrmMain.TvKeyFirst(AKey: Word; AKeyChar: WideChar; AUp: Boolean): Boolean;
var
  Code, Seen: Integer;
begin
  Code := (Integer(AKey) shl 16) or Ord(AKeyChar);
  if AUp then
    Code := Code or Integer($40000000);
  for Seen in FTvKeysSeen do
    if Seen = Code then
      Exit(False);
  FTvKeysSeen := FTvKeysSeen + [Code];
  Result := True;
end;

function TfrmMain.TvKey(AKey: Word; AKeyChar: WideChar): Boolean;
var
  Button, Was: Integer;
  What: string;
  OnPage: Boolean;
begin
  Button := -1;
  What := '';
  // the page alone: no menu, library or cover chooser over it
  OnPage := not FPadMenu.Showing and not LibraryShowing and not ((FCoverPick <> nil) and FCoverPick.Showing);
  case AKey of
    vkUp: Button := PAD_UP;
    vkDown: Button := PAD_DOWN;
    vkLeft: Button := PAD_LEFT;
    vkRight: Button := PAD_RIGHT;
    // the D-pad's middle (OK / Select): on the page the menu - the
    // Shield remote's menu-like button is its Settings button, which
    // Android keeps (owner, 11:23: "The menu button causes the Android
    // side-menu to appear"; chosen 11:2x: "OK on the page"); elsewhere a
    // pad's A - choose, open
    vkReturn:
      if OnPage then
        Button := PAD_MENU
      // the library alone: the book on OK's coming up, the menu when it is
      // held (zip 396; FormKeyUp, tmOkHoldTimer)
      else if LibraryShowing and not FPadMenu.Showing and not ((FCoverPick <> nil) and FCoverPick.Showing) then
      begin
        FOkWaiting := True;
        if tmOkHold = nil then
        begin
          tmOkHold := TTimer.Create(Self);
          tmOkHold.Interval := TV_OK_HOLD_MS;
          tmOkHold.OnTimer := tmOkHoldTimer;
        end;
        tmOkHold.Enabled := False;
        tmOkHold.Enabled := True;
        What := 'OK - the book when it comes up, the menu when held';
      end
      else
        Button := PAD_PLAY;
    // Play / Pause plays and pauses the book, and only that (owner,
    // 2026-11-27 11:21: "On the menu the Play/Pause button acts like a
    // press - it should use the central dpad"): over the menu, the
    // library or the cover chooser it does nothing
    vkMediaPlayPause, vkPlay:
      if OnPage then
        Button := PAD_PLAY
      else
        What := 'Play - nothing here (the page only)';
    // a Menu key, where a remote sends one (not the Shield's): the menu
    // (again: closed)
    vkApps, vkMenu: Button := PAD_MENU;
  end;
  Result := (Button >= 0) or (What <> '');
  if Button >= 0 then
    What := PAD_ACTIONS[Button]
  else if What = '' then
    What := 'not used';
  FTvWhat := What;
  // each key's first press into the log (zip 381's run: Up 38, Down 40,
  // Right 39, Play / Pause 179; OK and Menu never came)
  if TvKeyFirst(AKey, AKeyChar, False) then
    DebugLog(Format('tv: remote key %d (char %d) - %s', [AKey, Ord(AKeyChar), What]));
  if Button < 0 then
    Exit;
  // the library: Up from its top row of covers is the menu (OK opens the
  // book there) - the selection that did not move is at the top
  if (Button = PAD_UP) and LibraryShowing and not FPadMenu.Showing and not ((FCoverPick <> nil) and
    FCoverPick.Showing) and (FCoverSel >= 0) then
  begin
    Was := FCoverSel;
    PadPress(PAD_UP);
    if FCoverSel = Was then
      PadPress(PAD_MENU);
    Exit;
  end;
  PadPress(Button);
end;

procedure TfrmMain.FormKeyUp(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
begin
  // a TV only (set in FormCreate): a key that comes up without having
  // come down is one FMX does not pass on as a press - the log says
  if not FTV then
    Exit;
  if TvKeyFirst(Key, KeyChar, True) then
    DebugLog(Format('tv: remote key %d (char %d) up', [Key, Ord(KeyChar)]));
  // let go: its next coming down is a press - unless it comes at once
  // (TvKeyIgnored)
  if Key = FTvHeld then
    FTvHeld := 0;
  FTvLetGo := Key;
  FTvLetGoAt := TThread.GetTickCount64;
  // OK let go in the library before it was held long: the book (zip 396)
  if (Key = vkReturn) and FOkWaiting then
  begin
    FOkWaiting := False;
    if tmOkHold <> nil then
      tmOkHold.Enabled := False;
    if LibraryShowing and not FPadMenu.Showing then
      PadPress(PAD_PLAY);
  end;
end;

procedure TfrmMain.tmOkHoldTimer(Sender: TObject);
begin
  tmOkHold.Enabled := False;
  if not FOkWaiting then
    Exit;
  FOkWaiting := False;
  // (its coming up then does nothing)
  if LibraryShowing and not FPadMenu.Showing then
  begin
    DebugLog(Format('tv: OK held %d ms in the library - the menu', [TV_OK_HOLD_MS]));
    PadPress(PAD_MENU);
  end
  // Bedtime's page (zip 705): OK held is the menu there too
  else if BedtimeOnPage then
  begin
    DebugLog(Format('tv: OK held %d ms in Bedtime - the menu', [TV_OK_HOLD_MS]));
    ShowPadMenu;
  end;
end;

function TfrmMain.MenuRowOff(AIndex: Integer): Boolean;
var
  NoBook: Boolean;
  Why: string;
begin
  NoBook := EpubUnum1.Book = nil;
  case AIndex of
    // nothing to go back to
    MENU_RESUME: Result := NoBook;
    // a book with sound, on its page (zip 513)
    MENU_PLAY: Result := NoBook or (Length(EpubUnum1.Book.Clips) = 0) or LibraryShowing;
    // there already
    MENU_LIBRARY: Result := LibraryShowing;
    // the open book's, from its page
    MENU_CONTENTS: Result := NoBook or LibraryShowing;
    MENU_LEARN: Result := NoBook;
    // the open book's, or the one selected in the library (zip 447) - one
    // that cannot be read now has no covers to show (zip 450)
    MENU_COVER: Result := (MenuBook = '') or (LibraryShowing and (BookState(MenuBook) <> bsHere));
    // the library's, with a book selected that can be read now (owner
    // 15:41: "Selecting an unavailable book then opening the menu gives me
    // the option to Open it"; zip 450)
    MENU_OPEN_BOOK: Result := not LibraryShowing or (MenuBook = '') or (BookState(MenuBook) <> bsHere);
    // a copy here that may go (zip 444) - in the Downloaded library only,
    // a book of the device's own (zip 527, owner 19:06: "With zero books
    // on device I get offered "Remove the copy on this device" - that can
    // only happen on the Downloaded library": a BookManager book's
    // streaming cache counted as a copy)
    // zip 585, the owner: "Library - Book selected and downloaded/cached"
    // - in whichever library it is shown, the cache's copy of a streamed
    // book too (527 had left that out); a desktop's own files are the
    // user's and are never removed here (DeviceCopyFile)
    MENU_REMOVE: Result := (MenuBook = '') or (DeviceCopyFile(MenuBook, Why) = '');
    // a downloaded book with another place that has room (zip 685)
    MENU_MOVE: Result := (MenuBook = '') or (MovableFile(MenuBook) = '') or
      (Length(MoveTargetsFor(ExtractFileDir(MovableFile(MenuBook)), TFile.GetSize(MovableFile(MenuBook)))) = 0);
    // a streamed book its list lets be kept, readable now, not being
    // downloaded (zip 474)
    // every reader since zip 648 (the owner: "If it's not been downloaded
    // you should be able to download a copy") - a desktop's copy goes to
    // its Books folder; the page's menu still has it on a touch build only
    MENU_DOWNLOAD: Result := (MenuBook = '') or not MayDownload(MenuBook);
    // in an account of the link site, or still holding a pairing made by
    // its ticket (removed on the site: kept until signed out - zip 638)
    MENU_SIGN_OUT: Result := not FSiteClaimed and (FSiteTokens = '');
  else
    Result := False;
  end;
end;

function TfrmMain.TvKeyIgnored(AKey: Word): Boolean;
var
  Now_: UInt64;
  Why: string;
begin
  Result := False;
  // the D-pad's repeats scroll the page and walk the menu: kept
  case AKey of
    // (Back too, zip 395: held, it went from the book to the library and
    // out of the app)
    vkReturn, vkMediaPlayPause, vkPlay, vkApps, vkMenu, vkHardwareBack:
      ;
  else
    Exit;
  end;
  Now_ := TThread.GetTickCount64;
  Why := '';
  // held: Android repeats it (a key up lost: TV_KEY_HELD_MS on, a press
  // again)
  if (AKey = FTvHeld) and (Now_ - FTvHeldAt < TV_KEY_HELD_MS) then
    Why := Format('held down (%d ms since it came down)', [Now_ - FTvHeldAt])
  // (Play / Pause only: Back or OK pressed quickly twice are two)
  else if ((AKey = vkMediaPlayPause) or (AKey = vkPlay)) and (AKey = FTvLetGo) and
    (Now_ - FTvLetGoAt < TV_KEY_AGAIN_MS) then
    Why := Format('down again %d ms after it came up', [Now_ - FTvLetGoAt]);
  FTvHeldAt := Now_;
  if Why <> '' then
  begin
    DebugLog(Format('tv: remote key %d ignored - %s', [AKey, Why]));
    Exit(True);
  end;
  FTvHeld := AKey;
end;

procedure TfrmMain.TvKeyMappings;
const
  // Android's KeyEvent codes
  KEYCODE_DPAD_CENTER = 23;
  KEYCODE_ENTER = 66;
  KEYCODE_MENU = 82;
  KEYCODE_MEDIA_PLAY_PAUSE = 85;
  KEYCODE_NUMPAD_ENTER = 160;
var
  Service: IFMXKeyMappingService;
  Kind: TKeyKind;

  { What FMX makes of Android's key APlatform, for the log. }
  function Mapped(APlatform: Word): Word;
  begin
    Kind := TKeyKind.Unknown;
    Result := Service.PlatformKeyToVirtualKey(APlatform, Kind);
  end;

  { Android's key APlatform made FMX's AVirtual (a function key). }
  procedure Map(APlatform, AVirtual: Word; const AName: string);
  var
    Was: Word;
    OK: Boolean;
  begin
    Was := Mapped(APlatform);
    if Was = AVirtual then
    begin
      DebugLog(Format('tv: %s (Android key %d) is FMX''s key %d already (kind %d)', [AName, APlatform,
        AVirtual, Ord(Kind)]));
      Exit;
    end;
    if Was <> 0 then
      Service.UnregisterKeyMapping(APlatform);
    OK := Service.RegisterKeyMapping(APlatform, AVirtual, TKeyKind.Functional);
    DebugLog(Format('tv: %s (Android key %d) was FMX''s key %d - made key %d: %s', [AName, APlatform, Was,
      AVirtual, BoolToStr(OK, True)]));
  end;

begin
  if not TPlatformServices.Current.SupportsPlatformService(IFMXKeyMappingService, Service) then
  begin
    DebugLog('tv: no key mapping service - the remote''s OK and Menu cannot be mapped');
    Exit;
  end;
  // zip 381's run: OK and Menu never reached FormKeyDown (the D-pad's
  // arrows and Play / Pause did) - FMX has no virtual key for them
  Map(KEYCODE_DPAD_CENTER, vkReturn, 'OK');
  // Android TV's select keys are DPAD_CENTER, ENTER, NUMPAD_ENTER,
  // BUTTON_A and BUTTON_SELECT, all the same (the TV controllers page; a
  // pad's A unhandled comes again as DPAD_CENTER - Android's fallback)
  Map(KEYCODE_NUMPAD_ENTER, vkReturn, 'Numpad Enter');
  Map(KEYCODE_MENU, vkApps, 'Menu');
  DebugLog(Format('tv: FMX''s keys for Android''s Enter %d, Play / Pause %d', [Mapped(KEYCODE_ENTER),
    Mapped(KEYCODE_MEDIA_PLAY_PAUSE)]));
end;

function TfrmMain.PadMenuValue(AIndex: Integer): string;
const
  ON_OFF: array[Boolean] of string = ('Off', 'On');
var
  Kept, Why: string;
begin
  case AIndex of
    MENU_SIZE: Result := Format('%s  %d  %s', [#$2039, Round(View1.FontSize), #$203A]);
    MENU_SPEED: Result := Format('%s  %s  %s', [#$2039, lblSpeed.Text, #$203A]);
    MENU_DARK: Result := ON_OFF[FDark];
    MENU_UNAVAILABLE: Result := ON_OFF[not FHideUnavailable];
    MENU_COLUMNS:
      if FLibColumns < LIB_COLS_MIN then
        Result := Format('%s  Auto  %s', [#$2039, #$203A])
      else
        Result := Format('%s  %d  %s', [#$2039, FLibColumns, #$203A]);
    MENU_BIG_BOOK: Result := ON_OFF[not FLibPlain];
    MENU_FONT:
      if FReadFont = '' then
        Result := Format('%s  Default  %s', [#$2039, #$203A])
      else
        Result := Format('%s  %s  %s', [#$2039, FReadFont, #$203A]);
    MENU_BACKGROUND: Result := ON_OFF[FPlayBackground];
    // Select library: the one shown (zip 471; Android zip 480, the
    // desktops zip 484)
    MENU_LINK: Result := LibraryName(ShownLibrary);
    MENU_LEARN:
      if FBedtime then
        Result := READ_MODE_NAMES[2]
      else if FLearn then
        Result := READ_MODE_NAMES[1]
      else
        Result := READ_MODE_NAMES[0];
    MENU_SORT: Result := Format('%s  %s  %s', [#$2039, LIBRARY_SORT_NAMES[FLibrarySort], #$203A]);
    MENU_HIGHLIGHT: Result := Format('%s  %s  %s', [#$2039, HIGHLIGHT_NAMES[FHighUnit], #$203A]);
    // with the word alone: faded, the value without the arrows
    MENU_HIGH_TYPE:
      if FHighUnit = huWord then
        Result := HIGHLIGHT_TYPE_NAMES[FHighTrailing]
      else
        Result := Format('%s  %s  %s', [#$2039, HIGHLIGHT_TYPE_NAMES[FHighTrailing], #$203A]);
    MENU_HIGH_WORD: Result := ON_OFF[FHighWord];
    // the book's size, or what it is now (zip 474)
    MENU_DOWNLOAD:
      if MenuBook = '' then
        Result := ''
      else if not IsStreamName(MenuBook) then
        Result := 'on this ' + DeviceWord
      else if StreamDownloading(MenuBook) then
        Result := 'downloading'
      else if StreamBookSize(MenuBook) > 0 then
        Result := StoreText(StreamBookSize(MenuBook))
      else
        Result := '';
    // the copy's size, or why there is none to remove (zip 444)
    MENU_REMOVE:
      if MenuBook = '' then
        Result := ''
      else
      begin
        Kept := DeviceCopyFile(MenuBook, Why);
        if Kept <> '' then
          Result := StoreText(TFile.GetSize(Kept))
        else
          Result := Why;
      end;
    // Storage: a page of its own (zip 669 - the store's size is its Book
    // indexes row, StoreIndexesValue)
    MENU_STORE:
      Result := #$203A;
    // Move to...: where it is now (zip 685)
    MENU_MOVE:
      begin
        Result := '';
        Kept := MovableFile(MenuBook);
        if Kept <> '' then
          Result := 'on ' + DownloadPlaceName(ExtractFileDir(Kept)) + ' ' + #$203A;
      end;
  else
    Result := '';
  end;
end;

function TfrmMain.PadMenuFoot(AChange: Boolean): string;
begin
  // the words size the box; RefreshPadFoot draws the hints after Show
  FFootChange := AChange;
  Result := TPadMenu.HintsText(PadFootHints(FPadKeys));
end;

function TfrmMain.PadFootHints(AKeys: Boolean): TArray<TPadHint>;

  { The hint of button AButton (PAD_*), doing AText. }
  function One(AButton: Integer; const AText: string): TPadHint;
  var
    Origin: TSteamPadOrigin;
  begin
    Origin.Glyph := '';
    Origin.Name := '';
    if not AKeys and (FPad <> nil) then
      Origin := FPad.Origin(AButton, FDark);
    // a TV: the remote's buttons by their names
    if FTV then
      case AButton of
        PAD_PLAY: Origin.Name := 'OK';
        PAD_BACK: Origin.Name := 'Back';
        PAD_LEFT: Origin.Name := 'Left';
        PAD_RIGHT: Origin.Name := 'Right';
      end;
    // the keys (or no pad Steam knows): the key's name from the table
    if (Origin.Glyph = '') and (Origin.Name = '') then
      Origin.Name := ReaderMenuFirstKey(PAD_ACTIONS[AButton]);
    Result := TPadMenu.Hint(Origin.Glyph, Origin.Name, AText);
  end;

begin
  // a phone / tablet used by touch: no keys to name (a TV names its
  // remote's, a desktop its keys or pad; zip 454)
  if TouchBuild and not FTV and (FPad = nil) and not FKeyUsed then
    Exit(nil);
  Result := [One(PAD_PLAY, 'choose'), One(PAD_BACK, 'back')];
  if FFootChange then
    Result := Result + [One(PAD_LEFT, ''), One(PAD_RIGHT, 'change')];
end;

procedure TfrmMain.RefreshPadFoot;
begin
  if (FPadMenu <> nil) and FPadMenu.Showing then
    FPadMenu.SetHints(PadFootHints(FPadKeys));
end;

procedure TfrmMain.SetPadKeys(AKeys: Boolean);
begin
  // a key on a phone / tablet: its menus name keys from the next one on
  // (zip 454)
  if AKeys and not FKeyUsed then
  begin
    FKeyUsed := True;
    DebugLog('menu: a key came - the menus'' foot names keys from now on');
  end;
  if AKeys = FPadKeys then
    Exit;
  FPadKeys := AKeys;
  if AKeys then
    DebugLog('controls: the keyboard and mouse are the control method now - every menu names their keys')
  else
    DebugLog('controls: the pad is the control method now - every menu shows its buttons');
  // the Controls page is the method's own list: made again for the other
  // one, from its top - the two lists are not row for row (zip 578)
  if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_CONTROLS) and not FRemoteHelp then
  begin
    ShowControlsMenu;
    Exit;
  end;
  // only a foot of hints changes over (a folder's line stays)
  if (FPadMenu <> nil) and FPadMenu.Showing and FPadMenu.HasHints then
    RefreshPadFoot;
end;

procedure TfrmMain.PadMenuColors;
begin
  // the page's colours; the selected row a soft blue that suits each
  if FDark then
    FPadMenu.SetColors($FF23262E, View1.TextColor, $FF34405A)
  else
    FPadMenu.SetColors($FFFBFAF7, View1.TextColor, $FFD9E5F6);
end;

procedure TfrmMain.ShowPadMenu;
var
  Items: TArray<TPadMenuItem>;
  I, Id, First: Integer;
  Title: string;
begin
  // opened anew (not come back to from a row's page): its own rows, not
  // the submenu it was closed in (zip 587)
  if not FPadMenu.Showing and not FSubKeep then
    FSubRow := 0;
  FMenuMode := MODE_MAIN;
  FMainRows := MainMenuIds;
  SetLength(Items, Length(FMainRows));
  for I := 0 to High(FMainRows) do
  begin
    Id := FMainRows[I];
    // a phone: its own storage through the system's picker (the books
    // folder is the library already; owner: "the current Open File is
    // useless on Android")
    if (Id = MENU_OPEN) and BookFolderSupported then
    begin
      if Length(FBooksTrees) = 1 then
        Items[I] := TPadMenu.Item('Books folders', BookFolderName(FBooksTrees[0]))
      else if Length(FBooksTrees) > 1 then
        Items[I] := TPadMenu.Item('Books folders', IntToStr(Length(FBooksTrees)))
      else
        Items[I] := TPadMenu.Item('Books folders', 'none yet');
    end
    // a TV: Controls is the remote's page (zip 509)
    else if (Id = MENU_CONTROLS) and FTV then
      Items[I] := TPadMenu.Item('Remote', PadMenuValue(Id))
    // Play / Pause: what it does now (zip 513)
    else if (Id = MENU_PLAY) and FPlaying and not FLearn then
      Items[I] := TPadMenu.Item('Pause', PadMenuValue(Id))
    // a submenu's row: an arrow for its value (zip 587)
    else if IsSubMenu(Id) then
      Items[I] := TPadMenu.Item(READER_MENU_TEXTS[Id], #$203A)
    else
      // (the rows' words: uReaderMenu's, zip 581)
      Items[I] := TPadMenu.Item(READER_MENU_TEXTS[Id], PadMenuValue(Id));
    // with the word alone, the highlight's type and word say nothing
    if (Id = MENU_HIGH_TYPE) or (Id = MENU_HIGH_WORD) then
      Items[I].Dim := FHighUnit = huWord;
    // BookManager sends books to a phone (an iPhone / iPad too: zip 409)
    if Id = MENU_LINK then
      Items[I].Dim := not LinkSupported;
    // the rows that mean nothing here: faded (zip 396; the library leaves
    // them out - MainMenuIds)
    if MenuRowOff(Id) then
      Items[I].Dim := True;
  end;
  PadMenuColors;
  // the selection on the first row that means something here
  First := 0;
  while (First < High(FMainRows)) and MenuRowOff(FMainRows[First]) do
    Inc(First);
  // the library, a book selected: its title (owner 15:21: "If book
  // selected title should also display selected title")
  // and a book's menu: the open book's (zip 590, the owner: "In Book -
  // Menu should be headed with Book Title"). "EpubReader" is left for the
  // library with no book selected
  Title := 'EpubReader';
  if MenuBook <> '' then
    Title := MenuBookTitle;
  // a submenu: its row's words
  // (a book's own submenu keeps the book's title before them)
  if (FSubRow > 0) and LibraryShowing and (MenuBook <> '') and (FSubRow - 1 = MENU_THIS_BOOK) then
    Title := MenuBookTitle
  else if FSubRow > 0 then
    Title := READER_MENU_TEXTS[FSubRow - 1];
  FPadMenu.Show(Title, Items, First, PadMenuFoot(True));
  RefreshPadFoot;
end;

procedure TfrmMain.ShowContentsMenu;
var
  Items: TArray<TPadMenuItem>;
  I: Integer;
begin
  if lbToc.Count = 0 then
    Exit;
  FMenuMode := MODE_CONTENTS;
  SetLength(Items, lbToc.Count);
  for I := 0 to lbToc.Count - 1 do
    Items[I] := TPadMenu.Item(lbToc.Items[I]);
  PadMenuColors;
  FPadMenu.Show('Contents', Items, lbToc.ItemIndex, PadMenuFoot(False));
  RefreshPadFoot;
end;

procedure TfrmMain.ShowControlsMenu;

  { The index of pad action AName in PAD_ACTIONS (-1 = none). }
  function PadIndex(const AName: string): Integer;
  var
    K: Integer;
  begin
    Result := -1;
    if AName = '' then
      Exit;
    for K := 0 to High(PAD_ACTIONS) do
      if SameText(PAD_ACTIONS[K], AName) then
        Exit(K);
  end;

var
  Items: TArray<TPadMenuItem>;
  I, A, B, K: Integer;
  O1, O2: TSteamPadOrigin;
  Names, Title, Pics: string;
  Room, Aspect: Single;
  HasPic: Boolean;
  Probe: FMX.Graphics.TBitmap;
begin
  // the page's rows are uReaderInput's READER_CONTROLS since zip 621 -
  // GENERATED from tools/gen_reader_input.py's CONTROLS, one table for the
  // pad's page and the keyboard's (the two lists of zip 578 were written
  // here by hand)
  // a page shown before (the other method's) goes first
  KeysHelpEnd;
  PadPicEnd;
  FControlsPad := '';
  // a TV: the remote's page (zip 509)
  if FTV then
  begin
    ShowRemoteHelp;
    Exit;
  end;
  FMenuMode := MODE_CONTROLS;
  // THE CONTROL METHOD USED LAST decides what the page lists (zip 578):
  // the keyboard and mouse - or no pad at all - their keys, with the drawn
  // keyboard (zip 621); a pad its buttons, as Steam draws them
  // the Steam Deck: always its own controls - a keyboard and mouse are
  // not what it is held for (zip 629, the owner 00:18: "not relevant for
  // Steam Deck anyway"; its touch screen and track pads count as the
  // mouse elsewhere)
  if SteamOnDeck and (FPad <> nil) then
    DebugLog('controls: the Steam Deck - its own controls'' page')
  else if FPadKeys or (FPad = nil) then
  begin
    // why the keyboard's page (zip 629: the owner saw only it)
    if FPad = nil then
      DebugLog('controls: the keyboard and mouse''s page - no pad here (not a Steam build, or Steam not running)')
    else
      DebugLog('controls: the keyboard and mouse''s page - a key or the mouse was used last (pads connected: ' +
        IntToStr(FPad.PadCount) + ')');
    Items := nil;
    FKeysLit := nil;
    for I := 0 to High(READER_CONTROLS) do
      if READER_CONTROLS[I].Keys <> '' then
      begin
        Items := Items + [TPadMenu.Item(READER_CONTROLS[I].Text, READER_CONTROLS[I].Keys)];
        FKeysLit := FKeysLit + [READER_CONTROLS[I].Lit];
      end;
    // the keyboard above the rows (zip 628)
    Room := ControlsPicRoom(READER_KEYBOARD_WIDTH / READER_KEYBOARD_HEIGHT);
    PadMenuColors;
    FPadMenu.Show('Controls - keyboard and mouse', Items, 0, PadMenuFoot(False));
    FPadMenu.MinWidth := 0;
    RefreshPadFoot;
    ShowKeysHelp;
    DebugLog(Format('controls: the keyboard above the rows (%.0f px high)', [Room]));
    Exit;
  end;
  Items := nil;
  FPadPicRows := nil;
  for I := 0 to High(READER_CONTROLS) do
  begin
    A := PadIndex(READER_CONTROLS[I].PadA);
    if A < 0 then
      Continue;
    B := PadIndex(READER_CONTROLS[I].PadB);
    Items := Items + [TPadMenu.Item(READER_CONTROLS[I].Text)];
    // the row's buttons' pictures (zip 622): by the default layouts'
    // bindings (READER_PAD_PICS)
    Pics := '';
    for K := 0 to High(READER_PAD_PICS) do
      if SameText(READER_PAD_PICS[K].Action, READER_CONTROLS[I].PadA) or
        ((READER_CONTROLS[I].PadB <> '') and SameText(READER_PAD_PICS[K].Action, READER_CONTROLS[I].PadB)) then
        Pics := Trim(Pics + ' ' + READER_PAD_PICS[K].Pic);
    FPadPicRows := FPadPicRows + [Pics];
    O1 := FPad.Origin(A, FDark);
    O2 := Default(TSteamPadOrigin);
    if B >= 0 then
      O2 := FPad.Origin(B, FDark);
    // Steam's pictures; the names on the right when there are none
    if O1.Glyph <> '' then
      Items[High(Items)].Glyphs := Items[High(Items)].Glyphs + [O1.Glyph];
    if O2.Glyph <> '' then
      Items[High(Items)].Glyphs := Items[High(Items)].Glyphs + [O2.Glyph];
    Names := O1.Name;
    if O2.Name <> '' then
      Names := Names + ' / ' + O2.Name;
    if Length(Items[High(Items)].Glyphs) = 0 then
    begin
      if Names <> '' then
        Items[High(Items)].Value := Names
      else
        Items[High(Items)].Value := READER_CONTROLS[I].Fallback;
    end;
  end;
  Title := 'Controls';
  if FPad.PadName <> '' then
    Title := 'Controls - ' + FPad.PadName;
  // the pad the page is made for (ControlsFollowPad)
  FControlsPad := FPad.PadName + '|' + FPad.PadModel;
  // the pad's picture above the rows when its model's pictures are there
  // (zip 622; above since zip 628); else the rows alone, as before
  FPadPicModel := FPad.PadModel;
  HasPic := (FPadPicModel <> '') and (PadPicFile(FPadPicModel, 'idle') <> '');
  if HasPic then
  begin
    Aspect := 1.5;
    try
      Probe := FMX.Graphics.TBitmap.CreateFromFile(PadPicFile(FPadPicModel, 'idle'));
      try
        if (Probe.Width > 0) and (Probe.Height > 0) then
          Aspect := Probe.Width / Probe.Height;
      finally
        Probe.Free;
      end;
    except
      on E: Exception do
        DebugLog('controls: ' + PadPicFile(FPadPicModel, 'idle') + ' not read - ' + E.Message);
    end;
    Room := ControlsPicRoom(Aspect);
    DebugLog(Format('controls: the pad above the rows (%s, %.2f wide to 1, %.0f px high)', [FPadPicModel, Aspect,
      Room]));
  end
  else
    DebugLog(Format('controls: no picture of the pad (model "%s", pictures in "%s")', [FPadPicModel, PadPicFolder]));
  PadMenuColors;
  FPadMenu.Show(Title, Items, 0, PadMenuFoot(False));
  FPadMenu.MinWidth := 0;
  RefreshPadFoot;
  if HasPic then
    ShowPadPicHelp;
end;

procedure TfrmMain.ShowKeysHelp;
var
  K: Integer;
begin
  if FKeysBox = nil then
  begin
    FKeysBox := TRectangle.Create(Self);
    FKeysBox.HitTest := False;
    FKeysBox.Stroke.Kind := TBrushKind.None;
    FKeysBox.Fill.Kind := TBrushKind.Solid;
    // the remote's box's colour (ShowRemotePress)
    FKeysBox.Fill.Color := $E0101828;
    FKeysBox.XRadius := 12;
    FKeysBox.YRadius := 12;
    FKeysBox.Visible := False;
    SetLength(FKeysCaps, Length(READER_KEYBOARD));
    SetLength(FKeysNames, Length(READER_KEYBOARD));
    // in READER_KEYBOARD's order: the mouse's body under its buttons
    for K := 0 to High(READER_KEYBOARD) do
    begin
      FKeysCaps[K] := TRectangle.Create(Self);
      FKeysCaps[K].Parent := FKeysBox;
      FKeysCaps[K].HitTest := False;
      FKeysCaps[K].Stroke.Kind := TBrushKind.None;
      FKeysCaps[K].Fill.Kind := TBrushKind.Solid;
      FKeysNames[K] := nil;
      if READER_KEYBOARD[K].Caption <> '' then
      begin
        FKeysNames[K] := TLabel.Create(Self);
        FKeysNames[K].Parent := FKeysCaps[K];
        FKeysNames[K].Align := TAlignLayout.Client;
        FKeysNames[K].HitTest := False;
        FKeysNames[K].StyledSettings := FKeysNames[K].StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
        FKeysNames[K].TextSettings.HorzAlign := TTextAlign.Center;
        FKeysNames[K].TextSettings.VertAlign := TTextAlign.Center;
        FKeysNames[K].TextSettings.WordWrap := False;
        FKeysNames[K].Text := READER_KEYBOARD[K].Caption;
      end;
    end;
    FKeysTimer := TTimer.Create(Self);
    FKeysTimer.Enabled := False;
    FKeysTimer.Interval := KEYS_HELP_MS;
    FKeysTimer.OnTimer := KeysTimerTimer;
  end;
  // in the menu's picture room, above the rows (zip 628)
  FKeysBox.Parent := FPadMenu.PictureArea;
  FKeysHelp := True;
  FKeysDrawn := -2;
  FKeysDrawnW := -1;
  FKeysDrawnH := -1;
  KeysHelpFollow;
  FKeysTimer.Enabled := True;
  DebugLog(Format('controls: the keyboard page (its picture %.0f x %.0f px, window %d x %d)', [FKeysBox.Width,
    FKeysBox.Height, ClientWidth, ClientHeight]));
end;

procedure TfrmMain.KeysHelpFollow;
const
  { The box's own gap round the keys, px. }
  PAD = 12;
  { A key: in use (light text on it), not used (faint), lit (the readers'
    amber - the remote's lit button), the text on a lit key. }
  KEY_USED = $FF3C4864;
  KEY_FAINT = $FF232B3C;
  KEY_LIT = $FFFFBE28;
  TEXT_LIT = $FF101828;
var
  I, K: Integer;
  Lit: TArray<string>;
  U, Gap, W, H, Size, AW, AH: Single;
  IsLit: Boolean;
  P: string;
begin
  if not FKeysHelp or (FKeysBox = nil) then
    Exit;
  // the size: the menu's picture room (zip 628), centred in it; U = one
  // key's width, px
  AW := FPadMenu.PictureArea.Width;
  AH := FPadMenu.PictureArea.Height;
  U := (AW - 2 * PAD) / READER_KEYBOARD_WIDTH;
  if U * READER_KEYBOARD_HEIGHT > AH - 2 * PAD then
    U := (AH - 2 * PAD) / READER_KEYBOARD_HEIGHT;
  if U < 4 then
    U := 4;
  W := U * READER_KEYBOARD_WIDTH + 2 * PAD;
  H := U * READER_KEYBOARD_HEIGHT + 2 * PAD;
  FKeysBox.SetBounds((AW - W) / 2, (AH - H) / 2, W, H);
  Gap := U * 0.06;
  Size := U * 0.3;
  if Size < 8 then
    Size := 8;
  I := FPadMenu.Selected;
  Lit := nil;
  if (I >= 0) and (I <= High(FKeysLit)) then
    Lit := FKeysLit[I].Split([' '], TStringSplitOptions.ExcludeEmpty);
  for K := 0 to High(READER_KEYBOARD) do
  begin
    IsLit := False;
    if READER_KEYBOARD[K].Id <> '' then
      for P in Lit do
        if P = READER_KEYBOARD[K].Id then
          IsLit := True;
    FKeysCaps[K].SetBounds(PAD + READER_KEYBOARD[K].X * U + Gap, PAD + READER_KEYBOARD[K].Y * U + Gap,
      READER_KEYBOARD[K].W * U - 2 * Gap, READER_KEYBOARD[K].H * U - 2 * Gap);
    // the mouse's body round, its buttons and wheel a little; keys a little
    if READER_KEYBOARD[K].Id = 'mouse' then
    begin
      FKeysCaps[K].XRadius := U * 1.1;
      FKeysCaps[K].YRadius := U * 1.1;
    end
    else
    begin
      FKeysCaps[K].XRadius := U * 0.12;
      FKeysCaps[K].YRadius := U * 0.12;
    end;
    if IsLit then
      FKeysCaps[K].Fill.Color := KEY_LIT
    else if READER_KEYBOARD[K].Used then
      FKeysCaps[K].Fill.Color := KEY_USED
    else
      FKeysCaps[K].Fill.Color := KEY_FAINT;
    if FKeysNames[K] <> nil then
    begin
      FKeysNames[K].TextSettings.Font.Size := Size;
      if IsLit then
        FKeysNames[K].TextSettings.FontColor := TEXT_LIT
      else
        FKeysNames[K].TextSettings.FontColor := TAlphaColors.White;
    end;
  end;
  FKeysDrawn := I;
  FKeysDrawnW := Round(AW);
  FKeysDrawnH := Round(AH);
  FKeysBox.Visible := True;
  FKeysBox.BringToFront;
end;

procedure TfrmMain.KeysHelpEnd;
begin
  if FKeysTimer <> nil then
    FKeysTimer.Enabled := False;
  if not FKeysHelp then
    Exit;
  FKeysHelp := False;
  if FKeysBox <> nil then
    FKeysBox.Visible := False;
end;

procedure TfrmMain.KeysTimerTimer(Sender: TObject);
begin
  // the page left (Back, another menu, the method changed - ShowControlsMenu
  // ends it itself then): the picture goes with it
  if not FKeysHelp or (FPadMenu = nil) or not FPadMenu.Showing or (FMenuMode <> MODE_CONTROLS) then
  begin
    KeysHelpEnd;
    Exit;
  end;
  // another row, or the window's size changed: drawn again
  if (FPadMenu.Selected <> FKeysDrawn) or (FKeysDrawnW <> Round(FPadMenu.PictureArea.Width)) or
    (FKeysDrawnH <> Round(FPadMenu.PictureArea.Height)) then
    KeysHelpFollow;
end;

function TfrmMain.PadPicFolder: string;
var
  Dir: string;
  I: Integer;
begin
  if FPadPicFolder <> '' then
    Exit(FPadPicFolder);
  Result := '';
  Dir := ExcludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
  {$IF Defined(MACOS) and not Defined(IOS)}
  // the bundle's Contents/Resources/pads (Dir is Contents/MacOS), where
  // tools/deploy_redist.py's entries put them
  Result := System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(ExtractFileDir(Dir), 'Resources'), 'pads');
  if not DirectoryExists(Result) then
    Result := '';
  {$ENDIF}
  // beside the program (Windows: tools\postbuild.bat; Linux: Deploy)
  if Result = '' then
  begin
    Result := System.IOUtils.TPath.Combine(Dir, 'pads');
    if not DirectoryExists(Result) then
      Result := '';
  end;
  // a build run from the repository: its art/pads/render
  if Result = '' then
    for I := 0 to PAD_PIC_LEVELS do
    begin
      Result := System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(Dir, 'art'),
        'pads'), 'render');
      if DirectoryExists(Result) then
        Break;
      Result := '';
      if ExtractFileDir(Dir) = Dir then
        Break;
      Dir := ExtractFileDir(Dir);
    end;
  FPadPicFolder := Result;
  if Result <> '' then
    DebugLog('controls: the pads'' pictures from ' + Result)
  else
    DebugLog('controls: no pads'' pictures (no "pads" folder beside the program - tools/render_pad.py, art/pads/README.md)');
end;

function TfrmMain.PadPicFile(const AModel, AName: string): string;
begin
  Result := '';
  if (AModel = '') or (AName = '') or (PadPicFolder = '') then
    Exit;
  Result := System.IOUtils.TPath.Combine(PadPicFolder, AModel + '-' + AName + '.png');
  if not FileExists(Result) then
    Result := '';
end;

procedure TfrmMain.ShowPadPicHelp;
begin
  if FPadPicBox = nil then
  begin
    FPadPicBox := TRectangle.Create(Self);
    FPadPicBox.HitTest := False;
    FPadPicBox.Stroke.Kind := TBrushKind.None;
    FPadPicBox.Fill.Kind := TBrushKind.Solid;
    // the remote's box's colour (ShowRemotePress)
    FPadPicBox.Fill.Color := $E0101828;
    FPadPicBox.XRadius := 12;
    FPadPicBox.YRadius := 12;
    FPadPicBox.Padding.Rect := RectF(12, 12, 12, 12);
    FPadPicBox.Visible := False;
    FPadPicImage := TImage.Create(Self);
    FPadPicImage.Parent := FPadPicBox;
    FPadPicImage.Align := TAlignLayout.Client;
    FPadPicImage.HitTest := False;
    FPadPicImage.WrapMode := TImageWrapMode.Fit;
    FPadPicTimer := TTimer.Create(Self);
    FPadPicTimer.Enabled := False;
    FPadPicTimer.Interval := KEYS_HELP_MS;
    FPadPicTimer.OnTimer := PadPicTimerTimer;
  end;
  // in the menu's picture room, above the rows (zip 628)
  FPadPicBox.Parent := FPadMenu.PictureArea;
  FPadPicHelp := True;
  FPadPicShown := '';
  PadPicFollow;
  FPadPicTimer.Enabled := True;
  DebugLog(Format('controls: the pad page with its picture (%s, %.0f x %.0f px)', [FPadPicModel, FPadPicBox.Width,
    FPadPicBox.Height]));
end;

procedure TfrmMain.PadPicFollow;
const
  { The box's own gap round the picture, px. }
  PAD = 12;
var
  I: Integer;
  Names: TArray<string>;
  Pic, FileName: string;
  W, H, BW, BH, AW, AH: Single;
begin
  if not FPadPicHelp or (FPadPicBox = nil) then
    Exit;
  I := FPadMenu.Selected;
  Names := nil;
  if (I >= 0) and (I <= High(FPadPicRows)) then
    Names := FPadPicRows[I].Split([' '], TStringSplitOptions.ExcludeEmpty);
  // one button, or two in turn (paragraph back / on ...)
  Pic := 'idle';
  if Length(Names) > 0 then
    Pic := Names[Integer((TThread.GetTickCount64 div PAD_PIC_TURN_MS) mod UInt64(Length(Names)))];
  FileName := PadPicFile(FPadPicModel, Pic);
  if FileName = '' then
    FileName := PadPicFile(FPadPicModel, 'idle');
  if (FileName <> '') and (FileName <> FPadPicShown) then
  begin
    try
      FPadPicImage.Bitmap.LoadFromFile(FileName);
      FPadPicShown := FileName;
    except
      on E: Exception do
      begin
        DebugLog('controls: ' + FileName + ' not read - ' + E.Message);
        FPadPicShown := FileName;
      end;
    end;
  end;
  // the menu's picture room (zip 628), the picture's own shape, centred
  BW := FPadPicImage.Bitmap.Width;
  BH := FPadPicImage.Bitmap.Height;
  if (BW <= 0) or (BH <= 0) then
  begin
    BW := 16;
    BH := 10;
  end;
  AW := FPadMenu.PictureArea.Width;
  AH := FPadMenu.PictureArea.Height;
  H := AH - 2 * PAD;
  W := H * BW / BH;
  if W > AW - 2 * PAD then
  begin
    W := AW - 2 * PAD;
    H := W * BH / BW;
  end;
  if (W < 1) or (H < 1) then
    Exit;
  FPadPicBox.SetBounds((AW - W) / 2 - PAD, (AH - H) / 2 - PAD, W + 2 * PAD, H + 2 * PAD);
  FPadPicBox.Visible := True;
  FPadPicBox.BringToFront;
end;

procedure TfrmMain.PadPicEnd;
begin
  if FPadPicTimer <> nil then
    FPadPicTimer.Enabled := False;
  if not FPadPicHelp then
    Exit;
  FPadPicHelp := False;
  if FPadPicBox <> nil then
    FPadPicBox.Visible := False;
end;

procedure TfrmMain.PadPicTimerTimer(Sender: TObject);
begin
  // the page left (Back, another menu, the method changed - ShowControlsMenu
  // ends it itself then): the picture goes with it
  if not FPadPicHelp or (FPadMenu = nil) or not FPadMenu.Showing or (FMenuMode <> MODE_CONTROLS) then
  begin
    PadPicEnd;
    Exit;
  end;
  PadPicFollow;
end;

procedure TfrmMain.ControlsFollowPad;
var
  Row: Integer;
  InHand: string;
begin
  InHand := FPad.PadName + '|' + FPad.PadModel;
  if (InHand = FControlsPad) or (FPad.PadModel = '') then
    Exit;
  Row := FPadMenu.Selected;
  DebugLog('controls: the pad changed - ' + FControlsPad + ' to ' + InHand + ' (the page made again, row ' +
    IntToStr(Row) + ')');
  ShowControlsMenu;
  if Row >= 0 then
    FPadMenu.Select(Row);
end;

function TfrmMain.ControlsPicRoom(AAspect: Single): Single;
var
  W: Single;
begin
  Result := 0;
  if (ClientWidth <= 0) or (ClientHeight <= 0) or (AAspect <= 0) then
    Exit;
  // the box: CONTROLS_SHARE of the width, no wider than CONTROLS_ASPECT
  // heights; made that wide whatever its rows need
  W := Min(ClientWidth * CONTROLS_SHARE, ClientHeight * CONTROLS_ASPECT);
  FPadMenu.NextWidthShare := W / ClientWidth;
  FPadMenu.MinWidth := W;
  // the picture across the box's inner width, at most CONTROLS_PIC_HIGH
  // of the window's height
  Result := Min((W - 2 * CONTROLS_BOX_PAD) / AAspect, ClientHeight * CONTROLS_PIC_HIGH);
  FPadMenu.NextPictureHeight := Result;
end;

function TfrmMain.ScanTranscribed: Integer;
var
  Folders, Files, Found: TArray<string>;
  Times: TArray<TDateTime>;
  I, J, Rehomed: Integer;
  Name, T: string;
  D: TDateTime;
  { The books found are read one at a time behind "Adding books" (a
    touch build; a desktop when a library's are among them). }
  Queued: Boolean;

  { Book AFile (a path, or a chosen folder's address) found: into Found
    unless the library or the queue has it already. }
  procedure Consider(const AFile: string; ATime: TDateTime);
  var
    K: Integer;
  begin
    // the library IS its folders on every platform (zip 558; a phone since
    // zip 325): a book there and not in the library goes in. Until 558 a
    // desktop took a book in only once ("seen"), so the books the old
    // limit of ten had pushed out never came back - the owner's Steam
    // build of 2026-11-24: 10 books shown, 44 names in "seen".
    // already in the library (opened from elsewhere)
    K := RecentIndex(AFile);
    if K >= 0 then
    begin
      // as a book streamed from BookManager, and now a file here too (sent
      // while streaming, zip 442): read from the device's own from now on -
      // its place, index and cover go with it (owner 15:50: "I sent A
      // Scandal in Bohemia to iPad then quit book manager. Everything was
      // unavailable"; zip 452 - RehomeBooks sees only the books folders
      // chosen and BookManager's lists, not a file in the Books folder).
      // THE OPEN BOOK TOO since zip 664 (the owner 2026-12-05 11:18:
      // Ender's Shadow downloaded while open stayed "Cached", Download
      // still offered - "If you download a cached book its location and
      // status should change"): its entry moves to the file now; the book
      // itself is read from where it was opened until it is opened again
      // (its cover chosen opens the file - FBookFile is still the stream's
      // name), and its place goes by the book's key, not the name
      if IsStreamName(FRecent[K].FileName) and not IsBookAddress(AFile) then
      begin
        DebugLog('library: ' + BookFileName(AFile) + ' read from this device''s copy from now on - ' + AFile);
        // where it came from, for when the copy is removed (zip 453)
        FRecent[K].Stream := FRecent[K].FileName;
        FRecent[K].FileName := AFile;
        Inc(Rehomed);
      end;
      Exit;
    end;
    // or waiting to be read into it. MY FAULT IN 325 (zip 328): with
    // "seen" no longer stopping it on a phone, every showing of the
    // library - one after each book read - queued the waiting books
    // again, and each came in two or three times
    for K := 0 to High(FScanQueue) do
      if SameFileName(BookFileName(FScanQueue[K]), BookFileName(AFile)) then
        Exit;
    for K := 0 to High(FScanDone) do
      if SameFileName(BookFileName(FScanDone[K].FileName), BookFileName(AFile)) then
        Exit;
    // or being read now, in its thread (zip 394)
    if (FScanCurrent <> '') and SameFileName(BookFileName(FScanCurrent), BookFileName(AFile)) then
      Exit;
    for K := 0 to High(Found) do
      if SameFileName(BookFileName(Found[K]), BookFileName(AFile)) then
        Exit;
    Found := Found + [AFile];
    Times := Times + [ATime];
  end;

begin
  Result := 0;
  // EpubBuilder's output folder (its settings, else Documents/EpubUnum/
  // Transcribed), and the shared Transcribed folder when that is another
  Folders := nil;
  Name := BuilderOutputFolder;
  if Name <> '' then
    Folders := [Name];
  Name := EpubUnumFolder(EU_TRANSCRIBED);
  if (Length(Folders) = 0) or not SameFileName(ExcludeTrailingPathDelimiter(ExpandFileName(Folders[0])),
    ExcludeTrailingPathDelimiter(ExpandFileName(Name))) then
    Folders := Folders + [Name];
  {$IF Defined(ANDROID)}
  // a phone has no File > Open: every book of the Books folder is in the
  // library as well (copied in over USB, or sent by BookManager) - and of
  // the Books folders on a memory card or USB drive (zip 501: Download to)
  Folders := Folders + OwnBooksFolders;
  {$ELSEIF Defined(IOS)}
  // iOS: every book anywhere in the app's Documents, which the Files app
  // and Finder show as "EpubReader" - Finder puts a book at its top, and
  // does not open the folders in it (owner's iPad, zip 404); the Books
  // folder is inside it
  Folders := Folders + [System.IOUtils.TPath.GetDocumentsPath];
  {$ENDIF}
  Found := nil;
  Times := nil;
  Rehomed := 0;
  for I := 0 to High(Folders) do
  try
    if not TDirectory.Exists(Folders[I]) then
      Continue;
    Files := TDirectory.GetFiles(Folders[I], '*.epub', TSearchOption.soAllDirectories);
    for J := 0 to High(Files) do
      // not one in a hidden folder (iOS keeps what Files deletes in
      // Documents/.Trash)
      if Pos(PathDelim + '.', Copy(Files[J], Length(Folders[I]) + 1, MaxInt)) = 0 then
        Consider(Files[J], TFile.GetLastWriteTime(Files[J]));
  except
    on E: Exception do
      DebugLog('library: ' + Folders[I] + ': ' + E.Message);
  end;
  {$IF not Defined(ANDROID) and not Defined(IOS)}
  // a desktop: the books Download book put in its Books folder (zip 651 -
  // the owner of 648's desktop download: no "Downloaded" mark, Download
  // still offered, not in the Downloaded library - this scan never looked
  // there). Only those (FDownloads): the folder also holds EpubBuilder's
  // books on its computer. A streamed entry of the same book moves to the
  // file (Consider), as a phone's has since zip 442
  for J := 0 to High(FDownloads) do
    if FileExists(FDownloads[J]) then
      Consider(FDownloads[J], TFile.GetLastWriteTime(FDownloads[J]));
  {$ENDIF}
  // Android: the books folders chosen in the system's picker - every book
  // in them and their folders, read where it is (zip 346), as last listed
  // (ListBooksFolders; a phone's order is by name, below: no time needed)
  for J := 0 to High(FFolderBooks) do
    Consider(FFolderBooks[J], 0);
  // a book downloaded keeps no copy in the cache as well (zip 664): the
  // download drops it at once (zip 497) except the open book's, which is
  // being read from it - that one goes here, at the first listing after
  // the book is closed or another opened (or the next start). A copy that
  // cannot go now (Windows: still open) is tried at the next listing
  for I := 0 to High(FRecent) do
    if IsStreamName(FRecent[I].Stream) and not IsStreamName(FRecent[I].FileName) and
      (IsBookAddress(FRecent[I].FileName) or FileExists(FRecent[I].FileName)) and
      StreamHasCopy(FRecent[I].Stream) and
      not ((EpubUnum1.Book <> nil) and (FBookFile <> '') and SameText(FRecent[I].Stream, FBookFile)) then
      StreamDropCopy(FRecent[I].Stream);
  if Rehomed > 0 then
  begin
    BuildRecentMenu;
    SaveSettings;
  end;
  if Length(Found) = 0 then
    Exit;
  // the oldest first: each goes in at the same place, so the newest ends
  // up nearest the front
  for I := 1 to High(Found) do
    for J := I downto 1 do
      if Times[J - 1] > Times[J] then
      begin
        T := Found[J - 1];
        Found[J - 1] := Found[J];
        Found[J] := T;
        D := Times[J - 1];
        Times[J - 1] := Times[J];
        Times[J] := D;
      end
      else
        Break;
  // A desktop too when a library's books are among them (zip 599): each
  // is read over the network - the Mac's log of 2026-12-03, a BookManager
  // just paired: 24 books, 21 s of a window that did nothing; the owner:
  // "a lengthy pause with no sign of what's going on ... It would be
  // infinitely better if progress and detail was shown". A desktop's own
  // files are read at once, as before.
  Queued := TouchBuild;
  for I := 0 to High(Found) do
    if IsStreamName(Found[I]) then
      Queued := True;
  if Queued then
  begin
    // A phone: one at a time from a timer, the library showing meanwhile
    // (zip 323: seven new books were ten seconds of a window that did
    // nothing - the owner thought it had hung). Result is 0: none is in
    // yet.
    // A batch copied to a phone has no order worth showing in its files'
    // times: by name (zip 331; the owner saw a "random-looking order").
    // (A library's books have no times either.)
    for I := 1 to High(Found) do
      for J := I downto 1 do
        if CompareText(BookFileName(Found[J - 1]), BookFileName(Found[J])) > 0 then
        begin
          T := Found[J - 1];
          Found[J - 1] := Found[J];
          Found[J] := T;
        end
        else
          Break;
    FScanQueue := FScanQueue + Found;
    FScanTotal := Length(FScanQueue) + Length(FScanDone) + Ord(FScanReading);
    LibraryNote(Format('Reading new books: %d of %d', [Length(FScanDone) + 1, FScanTotal]));
    tmScan.Enabled := True;
    // (ShowLibrary shows "Adding books" once the library is on the screen)
    if LibraryShowing then
      ScanFrame;
    Exit;
  end;
  for I := 0 to High(Found) do
  begin
    AddScanned(Found[I]);
    Inc(Result);
  end;
  BuildRecentMenu;
end;

procedure TfrmMain.ListBooksFolders;
var
  I, J: Integer;
  Books: TArray<string>;
  Note: string;
  Tick: Cardinal;
begin
  FFolderBooks := nil;
  FFolderBooksOK := True;
  FAwayTrees := nil;
  FUnreadTrees := nil;
  if FFolderBookSet = nil then
    FFolderBookSet := TDictionary<string, Boolean>.Create;
  FFolderBookSet.Clear;
  for I := 0 to High(FBooksTrees) do
  begin
    // a web library not shown: not asked for its list, nothing missed
    // (zip 471)
    if IsWebName(FBooksTrees[I]) and LibraryHides(FBooksTrees[I]) then
      Continue;
    Tick := TThread.GetTickCount;
    Books := BookFolderBooks(FBooksTrees[I], Note);
    if Note <> '' then
    begin
      FFolderBooksOK := False;
      FUnreadTrees := FUnreadTrees + [FBooksTrees[I]];
      // a folder on this device (not a BookManager or a web library): its
      // books faint, kept (zip 492)
      if not IsStreamName(FBooksTrees[I]) then
        FAwayTrees := FAwayTrees + [FBooksTrees[I]];
      DebugLog('library: the books folder ' + BookFolderName(FBooksTrees[I]) + ' could not be read - ' + Note);
      Continue;
    end;
    DebugLog(Format('library: %d book(s) in %s (%d ms)', [Length(Books), BookFolderName(FBooksTrees[I]),
      TThread.GetTickCount - Tick]));
    for J := 0 to High(Books) do
      if not FFolderBookSet.ContainsKey(Books[J]) then
      begin
        FFolderBookSet.Add(Books[J], True);
        FFolderBooks := FFolderBooks + [Books[J]];
      end;
  end;
end;

procedure TfrmMain.MarkUnavailable(AImg: TImage);
var
  Shade: TRectangle;
  Word_: TLabel;
begin
  Shade := TRectangle.Create(AImg);
  Shade.Parent := AImg;
  Shade.Align := TAlignLayout.Client;
  Shade.Fill.Color := $B0000000;
  Shade.Stroke.Kind := TBrushKind.None;
  Shade.HitTest := False;
  Word_ := TLabel.Create(Shade);
  Word_.Parent := Shade;
  // in the middle of the cover, both ways (owner 22:04: "a little smaller
  // (not much) and center horiz + vert"; zip 402)
  Word_.Align := TAlignLayout.Client;
  Word_.StyledSettings := Word_.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
    TStyledSetting.Style];
  Word_.TextSettings.FontColor := TAlphaColors.White;
  Word_.TextSettings.Font.Style := [TFontStyle.fsBold];
  Word_.TextSettings.HorzAlign := TTextAlign.Center;
  Word_.TextSettings.VertAlign := TTextAlign.Center;
  Word_.TextSettings.WordWrap := False;
  if FTV then
    Word_.TextSettings.Font.Size := 19
  else
    Word_.TextSettings.Font.Size := 12;
  Word_.Text := 'Unavailable';
  Word_.HitTest := False;
end;

procedure TfrmMain.MarkDownloaded(AImg: TImage; const AWord: string);
var
  Outer, Inner: TRectangle;
  Word_: TLabel;
  Pt: Single;
begin
  if FTV then
    Pt := 17
  else
    Pt := 11;
  // the outer border: black, around ...
  Outer := TRectangle.Create(AImg);
  Outer.Parent := AImg;
  Outer.Align := TAlignLayout.None;
  Outer.Position.X := 4;
  Outer.Position.Y := 4;
  Outer.Width := Round(Pt * 7.2) + 8;
  Outer.Height := Round(Pt * 1.7) + 8;
  Outer.Fill.Color := TAlphaColors.Black;
  Outer.Stroke.Kind := TBrushKind.None;
  Outer.XRadius := 3;
  Outer.YRadius := 3;
  Outer.HitTest := False;
  // ... the inner one: white, over a dark label - seen on any cover
  Inner := TRectangle.Create(Outer);
  Inner.Parent := Outer;
  Inner.Align := TAlignLayout.Client;
  Inner.Margins.Rect := TRectF.Create(2, 2, 2, 2);
  Inner.Fill.Color := $FF2B2F38;
  Inner.Stroke.Color := TAlphaColors.White;
  Inner.Stroke.Thickness := 2;
  Inner.XRadius := 2;
  Inner.YRadius := 2;
  Inner.HitTest := False;
  Word_ := TLabel.Create(Inner);
  Word_.Parent := Inner;
  Word_.Align := TAlignLayout.Client;
  Word_.StyledSettings := Word_.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size,
    TStyledSetting.Style];
  Word_.TextSettings.FontColor := TAlphaColors.White;
  Word_.TextSettings.Font.Style := [TFontStyle.fsBold];
  Word_.TextSettings.Font.Size := Pt;
  Word_.TextSettings.HorzAlign := TTextAlign.Center;
  Word_.TextSettings.VertAlign := TTextAlign.Center;
  Word_.TextSettings.WordWrap := False;
  Word_.Text := AWord;
  Word_.HitTest := False;
end;

function TfrmMain.BookFolderOf(const AName: string): string;
var
  I: Integer;
begin
  for I := 0 to High(FBooksTrees) do
    if BookInFolder(AName, FBooksTrees[I]) then
      Exit(BookFolderName(FBooksTrees[I]));
  Result := 'its books folder';
end;

procedure TfrmMain.RehomeBooks;
var
  Best: TDictionary<string, string>;
  A, Key, F, Now_, Was: string;
  I, Moved, ToLocal, ToStream: Integer;

  { AName can be read now: a books folder's listed this time, a streamed
    one's BookManager on the network, a path there. }
  function Here(const AName: string): Boolean;
  begin
    // a library not shown (zip 471): not read from there now. Only a
    // streamed book: the device's own copy is read whichever library is
    // shown (zip 483 hides it outside Downloaded - its entry stays on the
    // file, so a downloaded book is in Downloaded only)
    if IsStreamName(AName) and LibraryHides(AName) then
      Exit(False);
    // here (zip 526: BookState), and an address in this listing - not
    // merely "not known" (its folder not read)
    Result := (BookState(AName) = bsHere) and (not IsBookAddress(AName) or ((FFolderBookSet <> nil) and
      FFolderBookSet.ContainsKey(AName)));
  end;

begin
  if (FFolderBookSet = nil) or (Length(FFolderBooks) = 0) then
    Exit;
  Best := TDictionary<string, string>.Create;
  try
    // each book's copy to read (by its identity since zip 533, its file
    // name before): one that is there now, the device's
    // own before a streamed one
    for A in FFolderBooks do
    begin
      if not Here(A) then
        Continue;
      // by the book's identity (zip 533: BookKey)
      Key := BookKey(A);
      if not Best.TryGetValue(Key, Was) then
        Best.Add(Key, A)
      else if IsStreamName(Was) and not IsStreamName(A) then
        Best[Key] := A;
    end;
    Moved := 0;
    ToLocal := 0;
    ToStream := 0;
    for I := 0 to High(FRecent) do
    begin
      F := FRecent[I].FileName;
      // the open book: as it is (it is being read from where it is)
      if (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(F, FBookFile) then
        Continue;
      if not Best.TryGetValue(BookKey(F), Now_) or SameText(Now_, F) then
        Continue;
      // to the copy there now; from BookManager's to the device's own
      if not Here(F) or (IsStreamName(F) and not IsStreamName(Now_)) then
      begin
        // from BookManager's to the device's: where it came from kept (zip
        // 453)
        if IsStreamName(F) and not IsStreamName(Now_) then
          FRecent[I].Stream := F;
        FRecent[I].FileName := Now_;
        Inc(Moved);
        if IsStreamName(Now_) then
          Inc(ToStream)
        else
          Inc(ToLocal);
      end;
    end;
  finally
    Best.Free;
  end;
  if Moved = 0 then
    Exit;
  DebugLog(Format('library: %d book(s) now read from another copy - %d from a books folder here, %d from ' +
    'BookManager (the device''s own first; places, indexes and covers go with them)', [Moved, ToLocal,
    ToStream]));
  BuildRecentMenu;
  SaveSettings;
end;

procedure TfrmMain.ShowFoldersMenu;
var
  Items: TArray<TPadMenuItem>;
  I: Integer;
  Away: Boolean;
  T: string;
begin
  FMenuMode := MODE_FOLDERS;
  Items := nil;
  for I := 0 to High(FBooksTrees) do
  begin
    // a card or drive taken out: said (zip 492)
    Away := False;
    for T in FAwayTrees do
      if SameText(T, FBooksTrees[I]) then
        Away := True;
    if Away then
      Items := Items + [TPadMenu.Item(BookFolderName(FBooksTrees[I]), 'not there')]
    else
      Items := Items + [TPadMenu.Item(BookFolderName(FBooksTrees[I]))];
  end;
  // Select library in place of Get books from BookManager (zip 480)
  Items := Items + [TPadMenu.Item('Add a folder'), TPadMenu.Item('Select library', LibraryName(ShownLibrary)),
    TPadMenu.Item('Back')];
  PadMenuColors;
  // the phone's storage and a memory card are both in Android's picker
  FPadMenu.ShowText('Books folders', 'Every EPUB book in these folders and in their folders is in the library, ' +
    'read where it is. Add the phone''s folder, a memory card''s, or both - or Select library: BookManager ' +
    'on your computer, or the Public library.', Items, Length(FBooksTrees), '');
end;

procedure TfrmMain.ShowFolder(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FBooksTrees)) then
    Exit;
  FMenuMode := MODE_FOLDER;
  FFolderShown := AIndex;
  PadMenuColors;
  // a BookManager's books, streamed (zip 392)
  if IsStreamName(FBooksTrees[AIndex]) then
    FPadMenu.ShowText(BookFolderName(FBooksTrees[AIndex]), 'Its books are read from the computer while ' +
      'BookManager runs there. Taken off, they leave the library; pairing with it again brings them back.',
      [TPadMenu.Item('Take it off'), TPadMenu.Item('Keep it')], 1, '')
  else
    FPadMenu.ShowText(BookFolderName(FBooksTrees[AIndex]), 'Taken off, its books leave the library. They ' +
      'stay where they are; adding the folder again brings them back.', [TPadMenu.Item('Take it off'),
      TPadMenu.Item('Keep it')], 1, '');
end;

procedure TfrmMain.RemoveBooksFolder(AIndex: Integer);
var
  I, N: Integer;
  Tree: string;
begin
  if (AIndex < 0) or (AIndex > High(FBooksTrees)) then
    Exit;
  Tree := FBooksTrees[AIndex];
  Delete(FBooksTrees, AIndex, 1);
  // its books off the library (the open one closed)
  N := 0;
  for I := High(FRecent) downto 0 do
    if BookInFolder(FRecent[I].FileName, Tree) then
    begin
      if SameText(FBookFile, FRecent[I].FileName) then
      begin
        StopPlaying;
        EpubUnum1.Active := False;
        View1.Clear;
        FBookFile := '';
      end;
      Delete(FRecent, I, 1);
      Inc(N);
    end;
  BookFolderForget(Tree);
  DebugLog(Format('books folder: %s taken off, %d book(s) with it', [BookFolderName(Tree), N]));
  BuildRecentMenu;
  SaveSettings;
  ShowLibrary;
end;

procedure TfrmMain.ShowStartMenu;
var
  Items: TArray<TPadMenuItem>;
  Sel: Integer;
  Shown, Title: string;
begin
  // an empty library: Select library's rows under why it is empty (zip
  // 524, owner 18:29: "We got rid of all that text and replaced it with
  // this ... The other two options are rather pointless" - Choose a books
  // folder and Exit went; both are in the menu, which Menu opens from
  // here); one routine for every library's title (zip 520)
  FMenuMode := MODE_START;
  FLibraryFrom := MODE_START;
  Shown := ShownLibrary;
  Title := EmptyLibraryTitle(Shown);
  Items := LibraryRows(Shown, False, Sel);
  PadMenuColors;
  FPadMenu.Show(Title, Items, Sel, '');
end;

procedure TfrmMain.ShowAbout;
var
  Sound: string;
  P: Integer;
begin
  // the sound player's own words, without where its files are
  if FPlayer <> nil then
  begin
    Sound := FPlayer.Description;
    P := Pos(' from ', Sound);
    if P > 0 then
      Sound := Copy(Sound, 1, P - 1);
  end
  else
    Sound := 'none';
  DebugLog('about: ' + VersionText);
  FMenuMode := MODE_ABOUT;
  PadMenuColors;
  FPadMenu.ShowText('About EpubReader', 'EpubReader ' + VersionText + sLineBreak + 'Built ' + BuildStamp +
    sLineBreak + sLineBreak + 'Reads EPUB books aloud, the words highlighted as they are spoken.' + sLineBreak +
    sLineBreak + ABOUT_COPYRIGHT + sLineBreak + sLineBreak + 'Sound: ' + Sound + '.' + sLineBreak +
    'Licences: the outside components it is made with.', [TPadMenu.Item('OK'), TPadMenu.Item('Licences')],
    ABOUT_OK, '');
end;

procedure TfrmMain.ShowLicencesMenu(AIndex: Integer);
var
  Items: TArray<TPadMenuItem>;
  I: Integer;
begin
  FMenuMode := MODE_LICENCES;
  FLicences := ReaderLicences;
  SetLength(Items, Length(FLicences) + 1);
  for I := 0 to High(FLicences) do
    Items[I] := TPadMenu.Item(FLicences[I].Name, FLicences[I].Licence);
  Items[High(Items)] := TPadMenu.Item('Back');
  PadMenuColors;
  FPadMenu.Show('Licences', Items, EnsureRange(AIndex, 0, High(Items)), '');
end;

procedure TfrmMain.ShowLicence(AIndex, APage: Integer);
var
  Items: TArray<TPadMenuItem>;
  Title: string;
begin
  if (AIndex < 0) or (AIndex > High(FLicences)) then
    Exit;
  FMenuMode := MODE_LICENCE;
  FLicence := AIndex;
  FLicencePages := LicencePages(FLicences[AIndex].Text, LICENCE_PAGE_CHARS);
  FLicencePage := EnsureRange(APage, 0, High(FLicencePages));
  Title := FLicences[AIndex].Name + ' - ' + FLicences[AIndex].Licence;
  if Length(FLicencePages) > 1 then
    Title := Title + Format(' (%d of %d)', [FLicencePage + 1, Length(FLicencePages)]);
  // Next page while there is one (round to the first after the last);
  // Back to the list
  if Length(FLicencePages) > 1 then
    Items := [TPadMenu.Item('Next page'), TPadMenu.Item('Back')]
  else
    Items := [TPadMenu.Item('Back')];
  PadMenuColors;
  FPadMenu.ShowText(Title, FLicencePages[FLicencePage], Items, 0, '');
end;

procedure TfrmMain.miAboutClick(Sender: TObject);
begin
  ShowAbout;
end;

procedure TfrmMain.ShowNote(const ATitle, AText: string);
begin
  FMenuMode := MODE_NOTE;
  PadMenuColors;
  FPadMenu.ShowText(ATitle, AText, [TPadMenu.Item('OK')], 0, '');
end;

{ --- the link site: code-only linking (zip 638, notes/Link-protocol.md 6b) }

procedure TfrmMain.EnsureLinkId;
begin
  if FLinkId <> '' then
    Exit;
  // made once, kept: BookManager knows this reader by it, and the link
  // site too (zip 638)
  FLinkId := TGUID.NewGuid.ToString.Replace('{', '').Replace('}', '').ToLower;
  SaveSettings;
end;

function TfrmMain.LinkPaired: Boolean;
var
  Lines: TStringList;
  I: Integer;
begin
  Result := False;
  if Trim(FLinkTokens) = '' then
    Exit;
  Lines := TStringList.Create;
  try
    Lines.Text := FLinkTokens;
    for I := 0 to Lines.Count - 1 do
      if Lines.Names[I] <> '' then
        Exit(True);
  finally
    Lines.Free;
  end;
end;

procedure TfrmMain.StartPairing;
begin
  // a BookManager paired already: the link panel, as before (pairing
  // another one, or one renamed)
  if LinkPaired then
  begin
    StartLink;
    Exit;
  end;
  // none paired: the link site's code first, the 6-digit code its second
  // row (DECIDED, the owner 2026-12-04 01:15)
  if FMenuMode in [MODE_FOLDERS, MODE_MAIN] then
    StartSitePairing(FMenuMode)
  else
    StartSitePairing(MODE_START);
end;

procedure TfrmMain.StartSitePairing(AFrom: Integer);
begin
  FSiteFrom := AFrom;
  if FSiteClaimed then
  begin
    DebugLog('link site: no BookManager paired - this reader is in an account (asked again); the ' +
      'BookManagers heard are paired by ticket');
    FSiteError := '';
    // the BookManagers heard tried again now, not in TICKET_RETRY_MS
    FTicketNote := '';
    if FTicketTried <> nil then
      FTicketTried.Clear;
    ShowSitePanel;
    AskSite(False);
    if FStreams <> nil then
      FStreams.Look(False);
  end
  else if (FSiteCode <> '') and (Now < FSiteCodeUntil) then
  begin
    // the code shown before still works: shown again, asked about again
    DebugLog('link site: no BookManager paired - the code shown before, still good');
    ShowSitePanel;
    if tmSite <> nil then
      tmSite.Enabled := True;
  end
  else
  begin
    DebugLog('link site: no BookManager paired - a code of the link site asked for (the 6-digit code is the ' +
      'second way)');
    SiteStop;
    FSiteError := '';
    ShowSitePanel;
    AskSite(True);
  end;
end;

procedure TfrmMain.ShowSitePanel;
var
  Text: string;
  Items: TArray<TPadMenuItem>;
  Sel: Integer;
begin
  if FPadMenu = nil then
    Exit;
  // ONE way on the panel (zip 639 - the owner: "It's very confusing that
  // there are two link options here"): the site's code, or - in an
  // account - the BookManagers looked for; the 6-digit code only when the
  // site cannot be reached
  if FSiteClaimed then
  begin
    Text := Format('This %s is in your account at link.epubunum.com.', [DeviceWord]) + sLineBreak +
      sLineBreak + 'Looking for your BookManagers on the network - this closes by itself when one is paired. ' +
      'None found? Start BookManager on its computer.';
    if FTicketNote <> '' then
      Text := Text + sLineBreak + sLineBreak + FTicketNote;
    Items := [TPadMenu.Item('Close')];
    FSiteRows := [SITE_ROW_DONE];
    Sel := 0;
  end
  else if FSiteCode <> '' then
  begin
    Text := Format('Sign in at %s and add this code there:', [FSiteAddress]) + sLineBreak + sLineBreak +
      '        ' + FSiteCode + sLineBreak + sLineBreak + Format('This %s then pairs with every BookManager ' +
      'of your account by itself. The code works for %d minutes.', [DeviceWord, FSiteMinutes]);
    Items := [TPadMenu.Item('Cancel')];
    FSiteRows := [SITE_ROW_CANCEL];
    {$IF not Defined(ANDROID) and not Defined(IOS)}
    // a desktop: the site's page with the code in it - one press there
    Items := [TPadMenu.Item('Open in browser')] + Items;
    FSiteRows := [SITE_ROW_OPEN] + FSiteRows;
    {$ENDIF}
    Sel := 0;
  end
  else if FSiteError <> '' then
  begin
    Text := FSiteError + sLineBreak + sLineBreak + Format('Try again - or, with no internet, pair at ' +
      'BookManager instead: its Reader tab pairs this %s with a 6-digit code.', [DeviceWord]);
    Items := [TPadMenu.Item('Try again'), TPadMenu.Item('Pair at BookManager instead'),
      TPadMenu.Item('Cancel')];
    FSiteRows := [SITE_ROW_AGAIN, SITE_ROW_SIX, SITE_ROW_CANCEL];
    Sel := 0;
  end
  else
  begin
    Text := 'Asking link.epubunum.com for a code...';
    Items := [TPadMenu.Item('Cancel')];
    FSiteRows := [SITE_ROW_CANCEL];
    Sel := 0;
  end;
  FMenuMode := MODE_SITE;
  PadMenuColors;
  FPadMenu.ShowText('Pair with BookManager', Text, Items, Sel, '');
end;

procedure TfrmMain.AskSite(AWantCode: Boolean);
var
  Id, Key: string;
begin
  if FSiteBusy then
    Exit;
  EnsureLinkId;
  // the site knows this reader by its reader id (Link-protocol 6b)
  Id := FLinkId;
  Key := FSiteKey;
  FSiteBusy := True;
  TThread.CreateAnonymousThread(
    procedure
    var
      Site: TLinkSite;
      Others: TArray<TLinkSiteInstall>;
      Code: TLinkSiteCode;
      Claimed, Again: Boolean;
      Why: string;
    begin
      Code := Default(TLinkSiteCode);
      Claimed := False;
      Again := False;
      Why := '';
      Site := nil;
      try
        try
          Site := TLinkSite.Create(SITE_APP, Id, Key);
          // no name is sent: the device's is not the site's to know
          if Site.Key = '' then
            Site.Register('');
          try
            Claimed := Site.Status(Others);
          except
            on E: ELinkSite do
            begin
              if E.Status <> 401 then
                raise;
              // the site no longer knows this reader: made known again,
              // under the same id
              FreeAndNil(Site);
              Again := True;
              Site := TLinkSite.Create(SITE_APP, Id, '');
              Site.Register('');
              Claimed := Site.Status(Others);
            end;
          end;
          if AWantCode and not Claimed then
            Code := Site.AskCode;
        except
          on E: Exception do
            Why := E.Message;
        end;
        // a key made is kept whatever came after
        if (Site <> nil) and (Site.Key <> '') then
          Key := Site.Key;
      finally
        Site.Free;
      end;
      TThread.Queue(nil,
        procedure
        begin
          if not GSiteGone then
            SiteAnswered(Key, Again, Claimed, Code, Why);
        end);
    end).Start;
end;

procedure TfrmMain.SiteAnswered(const AKey: string; AAgain, AClaimed: Boolean; const ACode: TLinkSiteCode;
  const AError: string);
var
  Was, Changed: Boolean;
begin
  FSiteBusy := False;
  Changed := False;
  // the key is never logged
  if (AKey <> '') and (AKey <> FSiteKey) then
  begin
    if AAgain then
      DebugLog('link site: the site no longer knew this reader - made known again (reader id ' + FLinkId + ')')
    else
      DebugLog('link site: this reader made known to the site (' + SITE_APP + ', reader id ' + FLinkId + ')');
    FSiteKey := AKey;
    SaveSettings;
  end;
  if AError <> '' then
  begin
    DebugLog('link site: ' + AError);
    // a code shown stays (the next round asks again); none: said, with
    // Try again
    if FSiteCode = '' then
    begin
      FSiteError := 'link.epubunum.com could not be asked: ' + AError + '.';
      if (FMenuMode = MODE_SITE) and FPadMenu.Showing then
        ShowSitePanel;
    end;
    Exit;
  end;
  FSiteError := '';
  Was := FSiteClaimed;
  FSiteClaimed := AClaimed;
  if AClaimed <> Was then
  begin
    SaveSettings;
    Changed := True;
    if AClaimed then
    begin
      DebugLog('link site: this reader is in an account now - the code was typed on the site');
      // the BookManagers heard: paired by ticket at once (StreamUnpaired)
      FTicketNote := '';
      if FTicketTried <> nil then
        FTicketTried.Clear;
      if FStreams <> nil then
        FStreams.Look(False);
    end
    else
      DebugLog('link site: this reader is in no account now (removed on the site) - the pairings made by ' +
        'its tickets are kept until Sign out of the link site');
  end;
  if AClaimed then
  begin
    if FSiteCode <> '' then
      Changed := True;
    SiteStop;
  end
  else if ACode.Code <> '' then
  begin
    FSiteCode := ACode.Code;
    FSiteUrl := ACode.Url;
    FSiteAddress := ACode.Site;
    if FSiteAddress = '' then
      FSiteAddress := 'link.epubunum.com';
    FSiteMinutes := Max(1, ACode.ExpiresIn div 60);
    FSiteCodeUntil := Now + ACode.ExpiresIn / SecsPerDay;
    if tmSite = nil then
    begin
      tmSite := TTimer.Create(Self);
      tmSite.Enabled := False;
      tmSite.OnTimer := tmSiteTimer;
    end;
    tmSite.Interval := ACode.Interval * 1000;
    tmSite.Enabled := True;
    // (the code itself is not logged: it is what joins an account)
    DebugLog(Format('link site: a code shown, to type at %s - it works for %d minutes; asked whether it was ' +
      'typed every %d s', [FSiteAddress, FSiteMinutes, ACode.Interval]));
    Changed := True;
  end;
  // shown again only when it changed (each round would reset the row
  // selected)
  if Changed and (FMenuMode = MODE_SITE) and FPadMenu.Showing then
    ShowSitePanel;
  // in no account and no code shown (removed on the site while the panel
  // said "in your account" - zip 638 sat on "Asking..."): a code asked for
  if not AClaimed and (FSiteCode = '') and (FMenuMode = MODE_SITE) and FPadMenu.Showing then
  begin
    ShowSitePanel;
    AskSite(True);
  end;
end;

procedure TfrmMain.tmSiteTimer(Sender: TObject);
begin
  if GSiteGone or FSiteBusy then
    Exit;
  // the panel left: no more asking (the code is kept while it works -
  // StartPairing shows it again)
  if (FMenuMode <> MODE_SITE) or (FPadMenu = nil) or not FPadMenu.Showing then
  begin
    tmSite.Enabled := False;
    Exit;
  end;
  if (FSiteCode = '') or (Now > FSiteCodeUntil) then
  begin
    DebugLog('link site: the code ran out');
    SiteStop;
    FSiteError := 'The code ran out.';
    ShowSitePanel;
    Exit;
  end;
  AskSite(False);
end;

procedure TfrmMain.SiteStop;
begin
  if tmSite <> nil then
    tmSite.Enabled := False;
  FSiteCode := '';
  FSiteUrl := '';
  FSiteCodeUntil := 0;
end;

procedure TfrmMain.SiteRowChosen(AIndex: Integer);
begin
  if (AIndex < 0) or (AIndex > High(FSiteRows)) then
    Exit;
  case FSiteRows[AIndex] of
    SITE_ROW_OPEN:
      if LinkSiteOpen(FSiteUrl) then
        DebugLog('link site: the browser was asked for the code''s page')
      else
        DebugLog('link site: the browser could not be opened from here - the code is typed on the site by hand');
    SITE_ROW_SIX:
      begin
        // the code kept while it works; no asking meanwhile
        if tmSite <> nil then
          tmSite.Enabled := False;
        DebugLog('link site: Pair with a 6-digit code chosen - the link panel');
        StartLink;
      end;
    SITE_ROW_AGAIN:
      begin
        FSiteError := '';
        ShowSitePanel;
        AskSite(True);
      end;
    SITE_ROW_DONE:
      SiteCancel('Close');
  else
    SiteCancel('Cancel');
  end;
end;

procedure TfrmMain.SiteCancel(const AWhy: string);
begin
  // the code kept while it works (StartPairing shows it again); no asking
  if tmSite <> nil then
    tmSite.Enabled := False;
  DebugLog('link site: the panel closed - ' + AWhy);
  // Select library > BookManager not paired after all: the library shown
  // stays as it was (as StopLink)
  if FLibraryPending then
  begin
    FLibraryPending := False;
    DebugLog('library: no BookManager paired - ' + LibraryName(ShownLibrary) + ' stays shown');
  end;
  // back to where it was opened from (as LinkCancel); from a BookManager's
  // box in the link panel: the panel (zip 675)
  if (FSiteFrom = MODE_LINK) and LinkRunning then
    ShowLinkPanel
  else if FSiteFrom = MODE_FOLDERS then
    ShowFoldersMenu
  else if FSiteFrom = MODE_MAIN then
  begin
    ShowPadMenu;
    SelectMain(MENU_LINK);
  end
  else if TouchBuild and LibraryShowing and (ShownBookCount = 0) and (Length(FScanQueue) = 0) and
    not FScanReading then
    ShowStartMenu
  else
  begin
    FPadMenu.Hide;
    OfferBooksIfEmpty;
  end;
end;

procedure TfrmMain.ShowSignOut;
var
  Gone: TStringList;
  N: Integer;
  Text: string;
begin
  // the pairings it would forget
  Gone := TStringList.Create;
  try
    Gone.Text := FSiteTokens;
    N := 0;
    while N < Gone.Count do
      if Trim(Gone[N]) = '' then
        Gone.Delete(N)
      else
        Inc(N);
    N := Gone.Count;
  finally
    Gone.Free;
  end;
  if N = 0 then
    Text := 'No BookManager was paired through it.'
  else if N = 1 then
    Text := 'The BookManager paired through it is forgotten here: pair with it again to read its books.'
  else
    Text := Format('The %d BookManagers paired through it are forgotten here: pair with them again to read ' +
      'their books.', [N]);
  FMenuMode := MODE_SIGN_OUT;
  PadMenuColors;
  FPadMenu.ShowText('Sign out of the link site', Format('This %s leaves your account at link.epubunum.com.',
    [DeviceWord]) + sLineBreak + sLineBreak + Text + ' A BookManager paired with a 6-digit code stays paired.',
    [TPadMenu.Item('Sign out'), TPadMenu.Item('Keep')], 1, '');
end;

procedure TfrmMain.SiteSignOut;
var
  Id, Key: string;
begin
  if FSiteBusy then
  begin
    ShowNote('Sign out of the link site', 'link.epubunum.com is being asked already - try again in a moment.');
    Exit;
  end;
  EnsureLinkId;
  Id := FLinkId;
  Key := FSiteKey;
  FSiteBusy := True;
  DebugLog('link site: Sign out of the link site chosen');
  ShowNote('Sign out of the link site', 'Signing out of link.epubunum.com...');
  TThread.CreateAnonymousThread(
    procedure
    var
      Site: TLinkSite;
      Reached: Boolean;
      Why: string;
    begin
      Reached := True;
      Why := '';
      // never made known: nothing to tell the site
      if Key <> '' then
        try
          Site := TLinkSite.Create(SITE_APP, Id, Key);
          try
            Site.Release;
          finally
            Site.Free;
          end;
        except
          on E: ELinkSite do
          begin
            Why := E.Message;
            Reached := E.Status <> 0;
          end;
          on E: Exception do
          begin
            Why := E.Message;
            Reached := False;
          end;
        end;
      TThread.Queue(nil,
        procedure
        begin
          if not GSiteGone then
            SiteSignedOut(Reached, Why);
        end);
    end).Start;
end;

procedure TfrmMain.SiteSignedOut(AReached: Boolean; const AError: string);
var
  N: Integer;
  Text: string;
begin
  FSiteBusy := False;
  if not AReached then
  begin
    DebugLog('link site: Sign out - the site was not reached (' + AError + '): nothing changed');
    Text := Format('link.epubunum.com could not be reached (%s). Nothing was changed: try again when this %s ' +
      'is on the internet.', [AError, DeviceWord]);
  end
  else
  begin
    // the site's no (no account any more, not known): signed out here all
    // the same
    if AError <> '' then
      DebugLog('link site: Sign out - the site answered "' + AError + '" - signed out here all the same');
    N := ForgetSiteTokens;
    FSiteClaimed := False;
    FSiteError := '';
    SiteStop;
    SaveSettings;
    DebugLog(Format('link site: signed out - %d pairing(s) made by its tickets forgotten', [N]));
    // their books faint, as a BookManager not paired
    if (N > 0) and (FStreams <> nil) then
      FStreams.Look(True);
    if N = 0 then
      Text := Format('This %s is out of your account at link.epubunum.com.', [DeviceWord])
    else
      Text := Format('This %s is out of your account at link.epubunum.com, and %d pairing(s) made through ' +
        'it are forgotten.', [DeviceWord, N]);
  end;
  // said in the box when it is still there
  if (FMenuMode = MODE_NOTE) and (FPadMenu <> nil) and FPadMenu.Showing then
    ShowNote('Sign out of the link site', Text);
end;

function TfrmMain.ForgetSiteTokens: Integer;
var
  Lines, Gone: TStringList;
  I: Integer;
begin
  Result := 0;
  Lines := TStringList.Create;
  Gone := TStringList.Create;
  try
    Lines.Text := FLinkTokens;
    Gone.Text := FSiteTokens;
    for I := Lines.Count - 1 downto 0 do
      if (Lines.Names[I] <> '') and (Gone.IndexOf(Lines.Names[I]) >= 0) then
      begin
        Lines.Delete(I);
        Inc(Result);
      end;
    if Result > 0 then
    begin
      if Lines.Count = 0 then
        FLinkTokens := ''
      else
        FLinkTokens := Lines.Text;
    end;
  finally
    Gone.Free;
    Lines.Free;
  end;
  FSiteTokens := '';
end;

procedure TfrmMain.StreamUnpaired(const AId, AName, AHost: string; APort: Integer);
var
  At: UInt64;
begin
  if GSiteGone or FTicketBusy or not FSiteClaimed or (FSiteKey = '') or (AId = '') or (AHost = '') or
    (APort <= 0) then
    Exit;
  if FTicketTried = nil then
    FTicketTried := TDictionary<string, UInt64>.Create;
  // once per BookManager per TICKET_RETRY_MS when it does not work (not at
  // every look)
  if FTicketTried.TryGetValue(LowerCase(AId), At) and (TThread.GetTickCount64 - At < TICKET_RETRY_MS) then
    Exit;
  DebugLog(Format('link site: %s (%s) heard, not paired - pairing by a ticket of the link site', [AName, AId]));
  PairByTicket(AId, AName, AHost, APort);
end;

procedure TfrmMain.PairByTicket(const AId, AName, AHost: string; APort: Integer);
var
  ServerId, Name, Host, ReaderId, Key: string;
  Port: Integer;
begin
  ServerId := AId;
  Name := AName;
  Host := AHost;
  Port := APort;
  EnsureLinkId;
  ReaderId := FLinkId;
  Key := FSiteKey;
  FTicketBusy := True;
  FTicketTried.AddOrSetValue(LowerCase(AId), TThread.GetTickCount64);
  TThread.CreateAnonymousThread(
    procedure
    var
      Client: TLinkClient;
      Site: TLinkSite;
      Info: TJSONObject;
      Token, Why, Ticket, Secret: string;
      Takes: Boolean;
      Version: Integer;
    begin
      Token := '';
      Why := '';
      Client := nil;
      Site := nil;
      try
        try
          // client = this reader's id: BookManager keeps the token under it
          // (Link-protocol 6b, as 6a's code)
          Client := TLinkClient.Create(Host, Port, ReaderId, '');
          Info := Client.Info;
          try
            Takes := Info.GetValue<Boolean>('ticket', False);
            Version := Info.GetValue<Integer>('link', 0);
          finally
            Info.Free;
          end;
          // a server of link 1 is sent nothing - no ticket either (zip 690,
          // Link-protocol 12d)
          if Version < LINK_PROOF_VERSION then
            Why := 'it speaks link 1 - needs updating'
          else if not Takes then
            Why := 'it takes no tickets (it is in no account at link.epubunum.com, or is an older build)'
          else
          begin
            Site := TLinkSite.Create(SITE_APP, ReaderId, Key);
            // link 2 (zip 695, Link-protocol 12c): BookManager answers a
            // proof; the token is made here from the ticket's secret
            Ticket := Site.Ticket(ServerId, Secret);
            Token := Client.PairTicket(Ticket, Secret, ReaderId, ServerId);
          end;
        except
          on E: Exception do
          begin
            Token := '';
            Why := E.Message;
          end;
        end;
      finally
        Site.Free;
        Client.Free;
      end;
      TThread.Queue(nil,
        procedure
        begin
          if not GSiteGone then
            TicketPaired(ServerId, Name, Token, Why);
        end);
    end).Start;
end;

procedure TfrmMain.TicketPaired(const AId, AName, AToken, AError: string);
var
  Lines: TStringList;
begin
  FTicketBusy := False;
  if AToken = '' then
  begin
    DebugLog(Format('link site: %s (%s) not paired by ticket - %s; tried again in %d minutes', [AName, AId,
      AError, TICKET_RETRY_MS div 60000]));
    FTicketNote := Format('%s: %s.', [AName, AError]);
    if (FMenuMode = MODE_SITE) and (FPadMenu <> nil) and FPadMenu.Showing then
      ShowSitePanel;
    Exit;
  end;
  // kept as a code's pairing is (token=id - zip 697), and as one by
  // ticket (Sign out of the link site forgets it); its name, to be shown
  // while it is away
  Lines := TStringList.Create;
  try
    Lines.Text := FLinkTokens;
    Lines.Add(AToken + '=' + LowerCase(AId));
    FLinkTokens := Lines.Text;
    Lines.Text := FSiteTokens;
    Lines.Add(AToken);
    FSiteTokens := Lines.Text;
    Lines.Text := FLinkNames;
    Lines.Values[LowerCase(AId)] := AName;
    FLinkNames := Lines.Text;
  finally
    Lines.Free;
  end;
  FTicketTried.Remove(LowerCase(AId));
  FTicketNote := '';
  SaveSettings;
  DebugLog(Format('link site: paired by ticket with %s (%s) - no code typed', [AName, AId]));
  // its books streamed from now on (the look finds the token)
  if FStreams <> nil then
    FStreams.Look(True);
  // the link site's panel shown (Select library > BookManager): it closes,
  // BookManager is the library shown (as a code's pairing - zip 560)
  if (FMenuMode = MODE_SITE) and (FPadMenu <> nil) and FPadMenu.Showing then
  begin
    if tmSite <> nil then
      tmSite.Enabled := False;
    FLibraryPending := False;
    FLibraryChoice := LIBRARY_BOOKMANAGER;
    SaveSettings;
    DebugLog('library: paired by ticket - BookManager is the library shown now');
    FPadMenu.Hide;
    ShowLibrary;
  end;
end;

procedure TfrmMain.StartLink;
{$IFDEF IOS}
var
  P: TLinkPeer;
  Heard, Typed: string;
  TypedHeard: Boolean;
{$ENDIF}
begin
  // a reader that streams, opening the panel with no paired BookManager on
  // the network: the panel closes by itself when one comes (zip 477) - not
  // when one is there already (the panel then is for pairing another, or
  // sending books)
  if not LinkRunning then
    FLinkAwaitsManager := (FStreams <> nil) and not BookManagerUp;
  {$IF Defined(IOS)}
  // the link is already up (the panel left open behind a note): its panel
  if LinkRunning then
  begin
    ShowLinkPanel;
    Exit;
  end;
  // a BookManager heard already (Bonjour, or the address typed): no
  // address asked (zip 435)
  Heard := '';
  TypedHeard := False;
  Typed := FManagerHost;
  if Pos(':', Typed) > 0 then
    Typed := Copy(Typed, 1, Pos(':', Typed) - 1);
  if FStreams <> nil then
    for P in FStreams.Finder.Peers do
      if (P.App = LINK_APP_MANAGER) and (P.Port > 0) then
      begin
        if Heard = '' then
          Heard := P.Host;
        if (Typed <> '') and SameText(P.Host, Typed) then
          TypedHeard := True;
      end;
  if Heard = '' then
  begin
    // none heard yet (BookManager started after the reader: zip 437):
    // the panel opens and waits for Bonjour, which looks again at once;
    // its Address... row asks for one
    DebugLog('link: no BookManager heard yet - Bonjour looks again; the panel waits (Address... types one)');
    if FStreams <> nil then
      FStreams.LookAgain;
    StartLinkServer;
    Exit;
  end;
  // an address typed that BookManager does not answer at (an old one):
  // forgotten - each round of the watcher waited for it
  if (FManagerHost <> '') and not TypedHeard then
  begin
    DebugLog(Format('link: BookManager answers at %s, not at the address typed ("%s") - that one forgotten',
      [Heard, FManagerHost]));
    SetManagerHost('');
  end;
  DebugLog('link: BookManager heard at ' + Heard + ' - no address asked');
  StartLinkServer;
  {$ELSE}
  // Android; the desktops since zip 487
  StartLinkServer;
  {$ENDIF}
end;

{$IFDEF IOS}
procedure TfrmMain.SetManagerHost(const AHost: string);
begin
  if AHost <> FManagerHost then
  begin
    DebugLog(Format('link: BookManager''s address is now "%s" (was "%s")', [AHost, FManagerHost]));
    FManagerHost := AHost;
    SaveSettings;
  end;
  // asked again from now on (a new watcher: the old one's port forgotten)
  if FStreams <> nil then
    FStreams.SetHost(FManagerHost);
end;
{$ENDIF}

procedure TfrmMain.StreamWatchShown;
begin
  if LinkRunning and (FMenuMode = MODE_LINK) then
    ShowLinkPanel;
end;

function TfrmMain.LinkSupported: Boolean;
begin
  // every reader since zip 487 (the desktops pair with BookManager and
  // stream its books too)
  Result := True;
end;

function TfrmMain.DeviceWord: string;
begin
  if FTV then
    Result := 'TV'
  else
  begin
    {$IF Defined(IOS)}
    Result := PhoneName;
    {$ELSEIF Defined(ANDROID)}
    Result := 'phone';
    {$ELSE}
    // a desktop (zip 487)
    Result := 'computer';
    {$ENDIF}
  end;
end;

procedure TfrmMain.StartLinkServer;
var
  Name: string;
  Finder: TLinkFinder;
begin
  // every reader since zip 487 (the desktops were left out)
  if not LinkRunning then
  begin
    // Look on this network's last words are not this panel's (zip 673)
    if (FStreams = nil) or not FStreams.Scanning then
      FScanNote := '';
    EnsureLinkId;
    Name := ReaderLinkName;
    if Name = '' then
      Name := 'Android phone';
    // where Cancel goes back to (from the link site's panel: where that
    // was opened from - zip 638)
    if FMenuMode in [MODE_FOLDERS, MODE_MAIN] then
      FLinkFrom := FMenuMode
    else if FMenuMode = MODE_SITE then
      FLinkFrom := FSiteFrom
    else
      FLinkFrom := MODE_START;
    // the server, the finder and the panel's state: uReaderLink (zip 430);
    // one for the form's life (a late event of a link ended finds it)
    if FReaderLink = nil then
    begin
      FReaderLink := TReaderLink.Create(Self);
      FReaderLink.OnShow := ShowLinkPanel;
      FReaderLink.OnRefresh := LinkRefresh;
      FReaderLink.OnTokens := LinkTokensChanged;
      FReaderLink.OnPaired := LinkPairedHere;
      FReaderLink.OnReceived := LinkBookReceived;
      FReaderLink.OnBye := LinkBye;
    end;
    // a TV / an iPhone / iPad: the link hears through the streaming finder
    Finder := nil;
    if FStreams <> nil then
      Finder := FStreams.Finder;
    FReaderLink.Start(Name, FLinkId, FBooksFolder, FLinkTokens, DeviceWord, Finder, FManagerHost);
    // a batch of books takes a while: the screen stays on meanwhile, and
    // the Wi-Fi saves no power (its first connections were dropped)
    UpdateScreenOn;
    if LinkRunning then
      LogWifi(WifiAwake(True));
  end;
  ShowLinkPanel;
end;

procedure TfrmMain.StopLink(const AWhy: string);
begin
  // Select library > BookManager not paired after all (Cancel, the app
  // left): the library shown stays as it was (zip 560)
  if FLibraryPending then
  begin
    FLibraryPending := False;
    DebugLog('library: no BookManager paired - ' + LibraryName(ShownLibrary) + ' stays shown');
  end;
  if not LinkRunning then
    Exit;
  FReaderLink.Stop;
  UpdateScreenOn;
  LogWifi(WifiAwake(False));
  DebugLog(Format('link: stopped - %s (%d book(s) received)', [AWhy, FReaderLink.Received]));
end;

function TfrmMain.LinkRunning: Boolean;
begin
  Result := (FReaderLink <> nil) and FReaderLink.Running;
end;

procedure TfrmMain.UpdateScreenOn;
var
  Want: Boolean;
begin
  Want := TouchBuild and (FPlaying or LinkRunning);
  if Want = FScreenKept then
    Exit;
  FScreenKept := Want;
  KeepScreenOn(Want);
  if Want and FPlaying then
    DebugLog('screen: kept on (reading aloud)')
  else if Want then
    DebugLog('screen: kept on (the link panel)')
  else
    DebugLog('screen: the system''s own timeout again');
end;

procedure TfrmMain.LinkCancel;
begin
  StopLink('Cancel');
  if FLinkFrom = MODE_FOLDERS then
    ShowFoldersMenu
  else if FLinkFrom = MODE_MAIN then
  begin
    ShowPadMenu;
    SelectMain(MENU_LINK);
  end
  else if TouchBuild and LibraryShowing and (ShownBookCount = 0) and (Length(FScanQueue) = 0) and
    not FScanReading then
    ShowStartMenu
  else
  begin
    FPadMenu.Hide;
    OfferBooksIfEmpty;
  end;
end;

procedure TfrmMain.ShowLinkPanel;
var
  Text, Short: string;
  Items: TArray<TPadMenuItem>;
  Sel, I, K: Integer;
  Again: Boolean;
  Ids, Names, Hosts: TArray<string>;
  Heard, Paired: TArray<Boolean>;
  Ports: TArray<Integer>;

  procedure AddRow(AKind: Integer; const AId: string; const AItem: TPadMenuItem);
  begin
    Items := Items + [AItem];
    FLinkRows := FLinkRows + [AKind];
    FLinkRowIds := FLinkRowIds + [AId];
  end;

begin
  if (FPadMenu = nil) or (FReaderLink = nil) then
    Exit;
  // shown again while it shows (Look on this network, the finder's
  // change): the row selected stays selected (zip 673)
  Again := FPadMenu.Showing and (FMenuMode = MODE_LINK);
  Items := nil;
  FLinkRows := nil;
  FLinkRowIds := nil;
  // ONE BOX, ITS ROWS SAY IT (zip 675; the owner 13:33 of the panel of
  // paragraphs: "That UI is UGLY" - and "y" to a BookManager a row, its
  // state as the value, no text but a code to type)
  // A BookManager asks to pair: its code - nothing else
  if FReaderLink.Code <> '' then
  begin
    FLinkPairId := '';
    Short := ServerShortName(FReaderLink.CodeFor);
    Text := Format('Type this code on %s:   %s %s' + sLineBreak + sLineBreak +
      'It works for 5 minutes. Not you? Refuse.', [Short, Copy(FReaderLink.Code, 1, 3),
      Copy(FReaderLink.Code, 4, MaxInt)]);
    AddRow(LINK_ROW_REFUSE, '', TPadMenu.Item('Refuse'));
    AddRow(LINK_ROW_CANCEL, '', TPadMenu.Item('Cancel'));
    FMenuMode := MODE_LINK;
    PadMenuColors;
    FPadMenu.ShowText('Pair with ' + Short, Text, Items, 1, '');
    Exit;
  end;
  LinkManagers(Ids, Names, Heard, Paired, Hosts, Ports);
  // A BookManager not paired, chosen: its own box - until it is paired
  if FLinkPairId <> '' then
  begin
    K := -1;
    for I := 0 to High(Ids) do
      if SameText(Ids[I], FLinkPairId) then
        K := I;
    if (K < 0) or Paired[K] then
      FLinkPairId := ''
    else
    begin
      if FSiteClaimed then
      begin
        Text := Format('This %s is in your account at link.epubunum.com: it pairs with %s by itself when %s ' +
          'is in the same account.', [DeviceWord, Names[K], Names[K]]);
        if FTicketNote <> '' then
          Text := Text + sLineBreak + sLineBreak + FTicketNote;
        AddRow(LINK_ROW_TICKET, Ids[K], TPadMenu.Item('Try again now'));
      end
      else
      begin
        Text := 'Pair through the link site: one code, typed at link.epubunum.com - then every BookManager of ' +
          'your account pairs by itself.';
        AddRow(LINK_ROW_SITE, Ids[K], TPadMenu.Item('Pair through the link site'));
      end;
      Text := Text + sLineBreak + sLineBreak + Format('Or on %s itself: choose %s on its Reader tab (a server ' +
        'with no window: its admin program''s Devices tab, Ask it to pair) - the code to type there then ' +
        'shows here.', [Names[K], ReaderLinkName]);
      AddRow(LINK_ROW_BACK, '', TPadMenu.Item('Back'));
      FMenuMode := MODE_LINK;
      PadMenuColors;
      FPadMenu.ShowText('Pair with ' + Names[K], Text, Items, 0, '');
      Exit;
    end;
  end;
  // The list: a BookManager a row, its state the value
  for I := 0 to High(Ids) do
    AddRow(LINK_ROW_MANAGER, Ids[I], TPadMenu.Item(Names[I], LinkManagerState(Ids[I], Heard[I], Paired[I])));
  // Look on this network (zip 673): how far, or what it found, the value
  if (FStreams <> nil) and FStreams.Scanning then
    AddRow(LINK_ROW_ADDRESS, '', TPadMenu.Item('Stop looking', FScanNote))
  else if FStreams <> nil then
  begin
    if FScanNote <> '' then
      AddRow(LINK_ROW_ADDRESS, '', TPadMenu.Item('Look on this network', FScanNote))
    else
      AddRow(LINK_ROW_ADDRESS, '', TPadMenu.Item('Look on this network', #$203A));
  end;
  AddRow(LINK_ROW_DONE, '', TPadMenu.Item('Done'));
  Sel := 0;
  if Again and (FPadMenu.Selected >= 0) and (FPadMenu.Selected <= High(Items)) then
    Sel := FPadMenu.Selected;
  // no text - but what a phone has been sent through it
  Text := '';
  if FReaderLink.Progress <> '' then
    Text := FReaderLink.Progress;
  if FReaderLink.Received > 0 then
  begin
    if Text <> '' then
      Text := Text + sLineBreak;
    Text := Text + Format('Received: %d book(s), the last "%s" - in the library.', [FReaderLink.Received,
      FReaderLink.Last]);
  end;
  FMenuMode := MODE_LINK;
  PadMenuColors;
  if Text <> '' then
    FPadMenu.ShowText('Private library', Text, Items, Sel, '')
  else
    FPadMenu.Show('Private library', Items, Sel, '');
end;

procedure TfrmMain.LinkFinderChange(Sender: TObject);
begin
  if FReaderLink <> nil then
    FReaderLink.FinderChange(Sender);
end;

procedure TfrmMain.LinkRefresh;
begin
  if FMenuMode = MODE_LINK then
    ShowLinkPanel;
end;

procedure TfrmMain.LinkTokensChanged(const AText: string);
begin
  FLinkTokens := AText;
  SaveSettings;
end;

procedure TfrmMain.LinkPairedHere(const AId, AName: string);
var
  P: TLinkPeer;
  I: Integer;
  Names: TStringList;
begin
  // its name kept, to be shown while it is away (zip 697)
  if LinkIsId(AId) and (AName <> '') then
  begin
    Names := TStringList.Create;
    try
      Names.Text := FLinkNames;
      if Names.Values[LowerCase(AId)] <> AName then
      begin
        Names.Values[LowerCase(AId)] := AName;
        FLinkNames := Names.Text;
        SaveSettings;
      end;
    finally
      Names.Free;
    end;
  end
  else
    // a BookManager from before zip 697 gave no id: its token is kept
    // under its name, which nothing streams by now
    DebugLog(Format('link: %s gave no id when it paired - it needs updating to stream its books here', [AName]));
  // a TV: the BookManager's books streamed from now on - all of them in
  // the library (zip 392; one taken off by hand comes back on pairing)
  if FStreams <> nil then
  begin
    for P in FStreams.Finder.Peers do
      if SameText(P.Id, AId) then
        for I := High(FStreamSeen) downto 0 do
          if SameText(FStreamSeen[I], P.Id) then
            Delete(FStreamSeen, I, 1);
    FReaderLink.Status := 'Paired with ' + AName + ': its books are in the library while it runs, read from ' +
      'the computer - nothing is copied to this ' + DeviceWord + '.';
    FStreams.Look(True);
    // BookManager was what Select library asked for (zip 560): shown now
    if FLibraryPending then
    begin
      FLibraryPending := False;
      FLibraryChoice := LIBRARY_BOOKMANAGER;
      SaveSettings;
      DebugLog('library: paired - BookManager is the library shown now');
    end;
    // the panel closes by itself a moment later (zip 432): the pairing's
    // answer goes out first (the server must not be freed under it), and
    // the line above is seen
    FLinkAwaitsManager := False;
    StartLinkAutoClose;
  end;
end;

procedure TfrmMain.StartLinkAutoClose;
begin
  if tmLinkClose = nil then
  begin
    tmLinkClose := TTimer.Create(Self);
    tmLinkClose.Enabled := False;
    tmLinkClose.Interval := 1500;
    tmLinkClose.OnTimer := LinkAutoClose;
  end;
  tmLinkClose.Enabled := False;
  tmLinkClose.Enabled := True;
end;

procedure TfrmMain.LinkCloseWhenUp;
begin
  if not FLinkAwaitsManager or not LinkRunning or (FReaderLink = nil) or not BookManagerUp then
    Exit;
  FLinkAwaitsManager := False;
  DebugLog('link: a paired BookManager is on the network now - the panel closes by itself');
  // BookManager was what Select library asked for (zip 560): shown now
  if FLibraryPending then
  begin
    FLibraryPending := False;
    FLibraryChoice := LIBRARY_BOOKMANAGER;
    SaveSettings;
    DebugLog('library: a paired BookManager came - it is the library shown now');
  end;
  FReaderLink.Status := 'BookManager is on the network: its books are in the library, read from the computer.';
  if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_LINK) then
    ShowLinkPanel;
  StartLinkAutoClose;
end;

procedure TfrmMain.LinkDone(const AWhy: string);
begin
  StopLink(AWhy);
  FPadMenu.Hide;
  // a TV: BookManager's books may have come (zip 392)
  if (FStreams <> nil) and LibraryShowing then
    ShowLibrary
  else
    OfferBooksIfEmpty;
end;

{$IFDEF IOS}
procedure TfrmMain.NowPlayingCommand(ACommand: TNowPlayingCommand; ASeconds: Double);
const
  NAMES: array [TNowPlayingCommand] of string = ('play', 'pause', 'play / pause', 'next sentence',
    'sentence before', 'a place on the bar');
var
  B: TEpubBook;
  C: Integer;
begin
  if ACommand = npcSeek then
    DebugLog(Format('lock screen: %s (%.1f s)', [NAMES[ACommand], ASeconds]))
  else
    DebugLog('lock screen: ' + NAMES[ACommand]);
  case ACommand of
    npcPlay:
      if not FPlaying then
        btnPlayClick(nil);
    npcPause:
      if FPlaying then
        StopPlaying;
    npcToggle:
      btnPlayClick(nil);
    npcNext:
      btnNextClipClick(nil);
    npcPrevious:
      btnPrevClipClick(nil);
    npcSeek:
      begin
        B := EpubUnum1.Book;
        if (B = nil) or (FAudioPath = '') then
          Exit;
        C := B.ClipAt(FAudioPath, ASeconds);
        if C >= 0 then
          GoClip(C);
      end;
  end;
  // told again at once (the place moved, or the rate)
  FNowShown := False;
  UpdateNowPlaying;
end;
{$ENDIF}

procedure TfrmMain.UpdateNowPlaying;
{$IFDEF IOS}
var
  B: TEpubBook;
  Elapsed, Expected, Rate: Double;
  Author: string;
{$ENDIF}
begin
  {$IFDEF IOS}
  B := EpubUnum1.Book;
  if (B = nil) or (FPlayer = nil) or (FPlayer.FileName = '') or LibraryShowing then
  begin
    if FNowShown then
      NowPlayingClear;
    FNowShown := False;
    Exit;
  end;
  Elapsed := FPlayer.Position;
  Rate := 0;
  if FPlaying then
    Rate := FPlayer.Speed;
  // where iOS has moved the place on to since it was told
  Expected := FNowElapsed + (TThread.GetTickCount64 - FNowAt) / 1000 * FNowRate;
  if FNowShown and (FNowPlaying = FPlaying) and SameText(FNowFile, FPlayer.FileName) and
    (Abs(Expected - Elapsed) < 2) then
    Exit;
  Author := '';
  if B.Creators.Count > 0 then
    Author := B.Creators[0];
  NowPlayingShow(B.Title, Author, FPlayer.Duration, Elapsed, Rate, CoverFile(FBookFile));
  FNowShown := True;
  FNowPlaying := FPlaying;
  FNowElapsed := Elapsed;
  FNowAt := TThread.GetTickCount64;
  FNowRate := Rate;
  FNowFile := FPlayer.FileName;
  {$ENDIF}
end;

procedure TfrmMain.LinkAutoClose(Sender: TObject);
begin
  tmLinkClose.Enabled := False;
  if not LinkRunning then
    Exit;
  if (FPadMenu <> nil) and (FMenuMode = MODE_LINK) then
    LinkDone('paired (or a paired BookManager back) - its books are streamed, the panel closed by itself')
  else
    StopLink('paired (or a paired BookManager back) - its books are streamed');
end;

function TfrmMain.StreamTwinOf(const ABook: string): string;
var
  T, N, Note: string;
begin
  Result := '';
  for T in FBooksTrees do
    if IsStreamName(T) then
      for N in StreamBooks(T, Note) do
        if SameBookKey(N, ABook) then
          Exit(N);
end;

function TfrmMain.DeviceCopyFile(const ABook: string; out AWhy: string): string;
var
  {$IFDEF IOS}
  Own: string;
  {$ENDIF}
  {$IF not Defined(ANDROID)}
  T: TStoreTarget;
  {$ENDIF}
  Mine: Boolean;
begin
  Result := '';
  AWhy := '';
  if ABook = '' then
    Exit;
  if IsStreamName(ABook) then
  begin
    // a copy kept of the streamed book (zip 443)
    Result := StreamCachedCopy(ABook);
    if Result = '' then
      AWhy := 'not kept here';
    Exit;
  end;
  // only this reader's own Books folder: a folder the user chose is theirs
  // (a memory card's or USB drive's too - zip 501) - and, since the storage
  // places (zip 684 - the owner 14:21: "Forward the Foundation is
  // downloaded - why can't I remove it here?", downloaded to Drive D: by
  // 682), a file Download book wrote wherever it put it, and any storage
  // place's own EpubUnum/Books
  Mine := (FBooksFolder <> '') and InOwnFolder(ABook, OwnBooksFolders);
  {$IF not Defined(ANDROID)}
  if not Mine then
  begin
    Mine := DownloadedHere(ABook);
    for T in StoreTargets do
      if (T.Root <> '') and SameText(Copy(ExpandFileName(ABook), 1,
        Length(IncludeTrailingPathDelimiter(ExpandFileName(T.Books)))),
        IncludeTrailingPathDelimiter(ExpandFileName(T.Books))) then
        Mine := True;
  end;
  {$ENDIF}
  {$IFDEF IOS}
  // an iPhone / iPad: its Documents are the app's own (Finder and Files
  // put books there)
  Own := IncludeTrailingPathDelimiter(ExpandFileName(System.IOUtils.TPath.GetDocumentsPath));
  Mine := Mine or SameText(Copy(ExpandFileName(ABook), 1, Length(Own)), Own);
  {$ENDIF}
  // a desktop's books are the user's files (Open a book): not removed here
  // - but a copy Download book wrote is (zip 648, the owner: "If you've
  // downloaded a book you should be able to remove it"); the Books folder
  // also holds EpubBuilder's books on its computer, never removed
  if not Mine or not FileExists(ABook) or (not TouchBuild and not DownloadedHere(ABook)) then
  begin
    AWhy := 'read where it is';
    Exit;
  end;
  // the only copy, or BookManager away: removed all the same - the
  // question says what follows (zip 453; zip 444 refused)
  Result := ABook;
end;

procedure TfrmMain.AskRemoveCopy;
var
  Why, Title, Twin, After: string;
  I: Integer;
begin
  FRemoveBook := MenuBook;
  FRemoveFile := DeviceCopyFile(FRemoveBook, Why);
  if FRemoveFile = '' then
    Exit;
  Title := ChangeFileExt(BookFileName(FRemoveBook), '');
  I := RecentIndexOf(FRecent, FRemoveBook);
  if (I >= 0) and (FRecent[I].Title <> '') then
    Title := FRecent[I].Title;
  // what follows, said before (zip 453)
  if IsStreamName(FRemoveBook) then
    After := Format('It is read from %s again while that can be reached, from where you were.',
      [LibraryName(StreamLibraryOf(FRemoveBook))])
  else
  begin
    Twin := TwinFor(FRemoveBook);
    if (Twin = '') and StreamListsUnknown then
      After := Format('BookManager has not been on the network since EpubReader started, so whether it has ' +
        'this book is not known: it goes from this %s and from the library, and comes back (from the start) ' +
        'if BookManager has it.', [DeviceWord])
    else if Twin = '' then
      After := Format('No BookManager has this book: it goes from this %s for good, and from the library.',
        [DeviceWord])
    else if StreamReachable(Twin) then
      After := 'BookManager still has it: it is read from there again, from where you were.'
    else
      After := 'BookManager has it, but is not on the network now: the book can be read again, from where you ' +
        'were, when BookManager is back.';
  end;
  FMenuMode := MODE_REMOVE;
  PadMenuColors;
  FPadMenu.ShowText('Remove the copy on this device', Format('Remove "%s" (%s) from this %s?' + sLineBreak +
    sLineBreak + '%s', [Title, StoreText(TFile.GetSize(FRemoveFile)), DeviceWord, After]),
    [TPadMenu.Item('Remove'), TPadMenu.Item('Keep')], 1, '');
end;

procedure TfrmMain.RemoveDeviceCopy;
var
  F, Book, Twin: string;
  I: Integer;
begin
  F := FRemoveFile;
  Book := FRemoveBook;
  FRemoveFile := '';
  FPadMenu.Hide;
  if (F = '') or not FileExists(F) then
    Exit;
  // a book of the device's own that a BookManager lists: its entry (its
  // place) goes to BookManager's copy - away or not, else the library
  // would take it for gone (zip 453)
  Twin := '';
  if not IsStreamName(Book) then
    Twin := TwinFor(Book);
  // the open book, when it is this one, closed first (it may be read from
  // that very file); its place kept for when it is opened from BookManager
  if (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(FBookFile, FRemoveBook) then
  begin
    StopPlaying;
    RememberBook;
    EpubUnum1.Active := False;
    View1.Clear;
    FBookFile := '';
    FAudioPath := '';
    FClip := -1;
    FSeekClip := -1;
  end;
  FRemoveBook := '';
  if System.SysUtils.DeleteFile(F) then
  begin
    DebugLog('library: the copy on this device removed - ' + F);
    // no longer one of Download book's (zip 648)
    for I := High(FDownloads) downto 0 do
      if SameFileName(ExpandFileName(FDownloads[I]), ExpandFileName(F)) then
        Delete(FDownloads, I, 1);
    I := RecentIndexOf(FRecent, Book);
    if (Twin <> '') and (I >= 0) and not IsStreamName(FRecent[I].FileName) then
    begin
      FRecent[I].FileName := Twin;
      DebugLog('library: ' + BookFileName(Book) + ' read from BookManager from now on');
      BuildRecentMenu;
      SaveSettings;
    end
    else if (Twin = '') and not IsStreamName(Book) then
      DebugLog('library: ' + BookFileName(Book) + ' - no BookManager has it: taken off the library');
  end
  else
    DebugLog(Format('library: the copy on this device not removed - %s (error %d)', [F, GetLastError]));
  // the library: the book from BookManager now (RehomeBooks), or gone
  // (DropMissingBooks)
  ShowLibrary;
end;

procedure TfrmMain.SelectCover(AIndex: Integer);
var
  I: Integer;
begin
  if (AIndex < 0) or (AIndex > High(FCoverImages)) or tmLibrary.Enabled or FOpening then
    Exit;
  // a tap meant for the menu box (as CoverChosen)
  if (FPadMenu <> nil) and (FPadMenu.Showing or (TThread.GetTickCount64 - FPadMenu.HiddenAt < 700)) then
    Exit;
  FCoverSel := AIndex;
  I := FCoverImages[AIndex].Tag;
  if (I >= 0) and (I <= High(FRecent)) then
    DebugLog('library: selected ' + BookFileName(FRecent[I].FileName));
  ShowCoverSelection;
  // the selected book may be opened next: the background takes it first
  PrepList;
end;

procedure TfrmMain.CoverMenu(AIndex: Integer);
begin
  SelectCover(AIndex);
  // not selected (a tap meant for the menu box, a book opening): no menu
  if (FCoverSel <> AIndex) or (FPadMenu = nil) or FPadMenu.Showing then
    Exit;
  DebugLog('library: a cover held - its menu');
  ShowPadMenu;
end;

function TfrmMain.MenuBook: string;
var
  I: Integer;
begin
  Result := '';
  // the library: the cover selected only - none selected, no book rows
  // (owner 2026-11-28 15:21; zip 447 - it was the open book then)
  if LibraryShowing then
  begin
    if (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
    begin
      I := FCoverImages[FCoverSel].Tag;
      if (I >= 0) and (I <= High(FRecent)) then
        Result := FRecent[I].FileName;
    end;
    Exit;
  end;
  if EpubUnum1.Book <> nil then
    Result := FBookFile;
end;

function TfrmMain.MainMenuIds: TArray<Integer>;
var
  L: TArray<Integer>;
  Book: Boolean;
  K: Integer;
  // (zip 705: Bedtime's rows)
  Rows: TArray<Integer>;

  { A row with conditions AConds, the row AId, is shown here and now. }
  function RowShown(AId: Integer; const AConds: TReaderMenuConds): Boolean;
  begin
    Result := False;
    if (mcTouch in AConds) and not TouchBuild then
      Exit;
    {$IFDEF IOS}
    // (an iOS app does not quit itself: no Exit - zip 418)
    if mcNotIOS in AConds then
      Exit;
    {$ENDIF}
    // state 2's rows: a book selected in the library
    if (mcBookSelected in AConds) and not Book then
      Exit;
    // a submenu's row that is the library's only (zip 587), or a book's
    // only (zip 592)
    if (mcLibrary in AConds) and not LibraryShowing then
      Exit;
    if (mcPage in AConds) and LibraryShowing then
      Exit;
    // a TV's row (Play / Pause: a pad and a keyboard have a button for
    // it), a phone's or tablet's (Back to the book) - zip 592
    if (mcTV in AConds) and not FTV then
      Exit;
    if (mcFinger in AConds) and (FTV or not TouchBuild) then
      Exit;
    // the books folders (Android) - an iPhone / iPad's library is its
    // books folder already; a desktop's "Open a book" left the menus in
    // zip 582 (a book is opened by its cover)
    if (mcFolders in AConds) and not BookFolderSupported then
      Exit;
    // a row that can do nothing now: left out (the library - owner
    // 15:21: "Do not display any options currently disabled on Library
    // Screen when menu opened"); without the condition ShowPadMenu
    // shows it faint
    if (mcOmitWhenOff in AConds) and MenuRowOff(AId) then
      Exit;
    Result := True;
  end;

  { Submenu AId has a row to show other than its Back; True for a row
    that is no submenu. A submenu with nothing in it is left out (zip
    588: "This book" when the book selected can be neither downloaded nor
    removed nor given a cover). }
  function HasRows(AId: Integer): Boolean;
  var
    J: Integer;
    Sub: Boolean;
  begin
    Sub := False;
    for J := Low(READER_MENU_SUB) to High(READER_MENU_SUB) do
      if READER_MENU_SUB[J].Parent = AId then
      begin
        Sub := True;
        if (READER_MENU_SUB[J].Id <> MENU_BACK) and RowShown(READER_MENU_SUB[J].Id,
          READER_MENU_SUB[J].Conds) then
          Exit(True);
      end;
    Result := not Sub;
  end;

  { The rows of menu ARows that are shown here and now. }
  procedure AddRows(const ARows: array of TReaderMenuRow);
  var
    J: Integer;
  begin
    for J := 0 to High(ARows) do
      if RowShown(ARows[J].Id, ARows[J].Conds) and HasRows(ARows[J].Id) then
        L := L + [ARows[J].Id];
  end;

begin
  // WHICH ROWS, IN WHICH ORDER: uReaderMenu's lists (zip 581), generated
  // from tools/gen_reader_menu.py's tables - nothing of it is written
  // here any more. The three states: the library with no book selected
  // (1), with one (2 - the same list, its mcBookSelected rows shown), a
  // book (3)
  L := nil;
  Book := LibraryShowing and (MenuBook <> '');
  // a submenu open (zip 587): its rows
  if FSubRow > 0 then
  begin
    for K := Low(READER_MENU_SUB) to High(READER_MENU_SUB) do
      if (READER_MENU_SUB[K].Parent = FSubRow - 1) and RowShown(READER_MENU_SUB[K].Id,
        READER_MENU_SUB[K].Conds) then
        L := L + [READER_MENU_SUB[K].Id];
  end
  else if LibraryShowing then
    AddRows(READER_MENU_LIBRARY)
  else
    AddRows(READER_MENU_PAGE);
  // Bedtime (zip 705, the owner: "You could actually exit or About I guess
  // but not much else"): the mode, About, Exit
  if FBedtime and not LibraryShowing and (FSubRow = 0) then
  begin
    Rows := L;
    L := nil;
    for K := 0 to High(Rows) do
      if (Rows[K] = MENU_LEARN) or (Rows[K] = MENU_ABOUT) or (Rows[K] = MENU_EXIT) then
        L := L + [Rows[K]];
  end;
  Result := L;
end;

function TfrmMain.MainRowId(ARow: Integer): Integer;
begin
  if (FMenuMode = MODE_MAIN) and (ARow >= 0) and (ARow <= High(FMainRows)) then
    Result := FMainRows[ARow]
  else
    Result := -1;
end;

procedure TfrmMain.SelectMain(AId: Integer);
var
  I, K, Was, Want: Integer;
  Rows: TArray<Integer>;

  { AId is a row of the list FSubRow gives now. }
  function Listed: Boolean;
  var
    J: Integer;
  begin
    Result := False;
    Rows := MainMenuIds;
    for J := 0 to High(Rows) do
      if Rows[J] = AId then
        Result := True;
  end;

begin
  if FMenuMode <> MODE_MAIN then
    Exit;
  for I := 0 to High(FMainRows) do
    if FMainRows[I] = AId then
    begin
      FPadMenu.Select(I);
      Exit;
    end;
  // not in the list shown: in the menu's own, or in a submenu (zip 587 -
  // a row's page comes back to the row wherever the table has put it)
  Was := FSubRow;
  Want := -1;
  FSubRow := 0;
  if Listed then
    Want := 0
  else
    for K := Low(READER_MENU_SUB) to High(READER_MENU_SUB) do
      if (Want < 0) and (READER_MENU_SUB[K].Id = AId) then
      begin
        FSubRow := READER_MENU_SUB[K].Parent + 1;
        if Listed then
          Want := FSubRow;
      end;
  if (Want < 0) or (Want = Was) then
  begin
    FSubRow := Was;
    Exit;
  end;
  FSubRow := Want;
  FSubKeep := True;
  try
    ShowPadMenu;
  finally
    FSubKeep := False;
  end;
  for I := 0 to High(FMainRows) do
    if FMainRows[I] = AId then
    begin
      FPadMenu.Select(I);
      Exit;
    end;
end;

procedure TfrmMain.SetMainValue(AId: Integer);
var
  I: Integer;
begin
  if (FPadMenu = nil) or (FMenuMode <> MODE_MAIN) then
    Exit;
  for I := 0 to High(FMainRows) do
    if FMainRows[I] = AId then
    begin
      FPadMenu.SetValue(I, PadMenuValue(AId));
      Exit;
    end;
end;

function TfrmMain.MenuBookTitle: string;
const
  // the box grows with its title: a long one cut
  TITLE_MAX = 40;
  // what a subtitle begins with (zip 593)
  SUBTITLE_MARKS: array[0..3] of string = (': ', ' - ', ' (', ' [');
  // a title is not cut to fewer characters than this at a mark
  TITLE_MIN = 3;
var
  B: string;
  I, K, Cut: Integer;
begin
  B := MenuBook;
  if B = '' then
    Exit('');
  Result := '';
  I := RecentIndexOf(FRecent, B);
  if I >= 0 then
    Result := FRecent[I].Title;
  if Result = '' then
    Result := ChangeFileExt(BookFileName(B), '');
  // too long: the title without its subtitle, when it has one - a
  // publisher's dc:title often carries its advertising (zip 593, the
  // owner's "Magician: The Sunday Times..." heading a menu: "The
  // advertising dc:.... they put in books makes it thru to menus"). A
  // title that fits is left whole ("2001: A Space Odyssey")
  if Length(Result) > TITLE_MAX then
  begin
    Cut := 0;
    for K := Low(SUBTITLE_MARKS) to High(SUBTITLE_MARKS) do
    begin
      I := Pos(SUBTITLE_MARKS[K], Result);
      if (I > TITLE_MIN) and ((Cut = 0) or (I < Cut)) then
        Cut := I;
    end;
    if Cut > 0 then
      Result := Trim(Copy(Result, 1, Cut - 1));
  end;
  if Length(Result) > TITLE_MAX then
    Result := Trim(Copy(Result, 1, TITLE_MAX - 3)) + '...';
  // why its rows are missing (zip 450)
  if BookState(B) <> bsHere then
    Result := Result + ' - unavailable';
end;

function TfrmMain.TwinFor(const ABook: string): string;
var
  I: Integer;
begin
  Result := StreamTwinOf(ABook);
  if Result <> '' then
    Exit;
  I := RecentIndexOf(FRecent, ABook);
  if I >= 0 then
    Result := FRecent[I].Stream;
end;

function TfrmMain.StreamListsUnknown: Boolean;
var
  T, Note: string;
begin
  Result := False;
  for T in FBooksTrees do
    if IsStreamName(T) then
    begin
      StreamBooks(T, Note);
      if Note <> '' then
        Exit(True);
    end;
end;

{ --- Select Library: BookManager or a web library (zip 471) }

function TfrmMain.ShownLibrary: string;
var
  Info: TWebLibraryInfo;
  {$IF not Defined(IOS) and not Defined(ANDROID)}
  I: Integer;
  {$ENDIF}
begin
  // an iPhone / iPad (zip 471), Android phones, tablets and TVs (zip 480)
  {$IF Defined(IOS) or Defined(ANDROID)}
  Result := LowerCase(FLibraryChoice);
  if (Result = LIBRARY_BOOKMANAGER) or (Result = LIBRARY_DOWNLOADED) or (Result = LIBRARY_CACHED) or
    ((Result <> '') and WebLibraryInfo(Result, Info)) then
    Exit;
  // none chosen (or one no longer offered): BookManager when paired, else
  // Public (notes/Link-protocol.md section 10)
  if FLinkTokens <> '' then
    Result := LIBRARY_BOOKMANAGER
  else
    Result := LIBRARY_PUBLIC;
  {$ELSE}
  // a desktop (zip 484): Downloaded, a web library, or BookManager (zip
  // 487)
  Result := LowerCase(FLibraryChoice);
  if (Result = LIBRARY_BOOKMANAGER) or (Result = LIBRARY_CACHED) or ((Result <> '') and
    WebLibraryInfo(Result, Info)) then
    Exit;
  // none chosen yet (a first start): Public - there is always something to
  // read (zip 653, the owner of the first start's empty Downloaded: "very
  // confusing ... the user should be switched to Public (as it will always
  // be available)"); paired with a BookManager: Private; books of its own
  // (a reader from before): Downloaded, as before
  if FLibraryChoice = '' then
  begin
    for I := 0 to High(FRecent) do
      if not IsStreamName(FRecent[I].FileName) then
        Exit(LIBRARY_DOWNLOADED);
    if FLinkTokens <> '' then
      Exit(LIBRARY_BOOKMANAGER);
    Exit(LIBRARY_PUBLIC);
  end;
  Result := LIBRARY_DOWNLOADED;
  {$ENDIF}
end;

function TfrmMain.LibraryName(const AId: string): string;
var
  Info: TWebLibraryInfo;
begin
  if WebLibraryInfo(AId, Info) then
    Result := Info.Name
  else if SameText(AId, LIBRARY_DOWNLOADED) then
    Result := 'Downloaded'
  else if SameText(AId, LIBRARY_CACHED) then
    Result := 'Cached'
  else
    // the library BookManager serves (zip 644, the owner: "It would be
    // better to call it "Private" then we'll have Private, Public and
    // Downloaded libraries" - the program keeps its name; its library is
    // named for what it is)
    Result := 'Private';
end;

function TfrmMain.LibraryHides(const AName: string): Boolean;
var
  Lib, Twin: string;
begin
  // the device's own books: in Downloaded (zip 483; the desktops too
  // since zip 484) - and, since zip 561, in the library that lists the
  // same book: BookManager's or a web library's view is ALL its books,
  // the ones with a copy here read from the copy and labelled
  // "Downloaded". Until 561 a book with a copy here was in Downloaded
  // only, and a BookManager serving the same books as this computer has
  // was an empty library ("All 24 of BookManager's books are on this
  // computer already" - the owner, 05:28: "Hahah...").
  // Cached (zip 585): the streamed books with a whole copy kept here,
  // whichever library they are of - and nothing else
  if SameText(ShownLibrary, LIBRARY_CACHED) then
    Exit(not (IsStreamName(AName) and StreamHasCopy(AName)));
  if not IsStreamName(AName) then
  begin
    if SameText(ShownLibrary, LIBRARY_DOWNLOADED) then
      Exit(False);
    // listed by the library now, else where the copy came from
    Twin := TwinFor(AName);
    Exit((Twin = '') or not SameText(StreamLibraryOf(Twin), ShownLibrary));
  end;
  Lib := StreamLibraryOf(AName);
  Result := (Lib <> '') and not SameText(Lib, ShownLibrary);
end;

function TfrmMain.ShownBookCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FRecent) do
    if not LibraryHides(FRecent[I].FileName) then
      Inc(Result);
end;

function TfrmMain.BookManagerUp: Boolean;
var
  T: string;
begin
  Result := False;
  for T in FBooksTrees do
    if IsStreamName(T) and not IsWebName(T) and StreamReachable(T) then
      Exit(True);
end;

procedure TfrmMain.WebLook(AForce: Boolean);
var
  Shown, Tree: string;
  I: Integer;
  Known: Boolean;
  Now_: UInt64;
begin
  Shown := ShownLibrary;
  // not a web library (Downloaded: zip 483)
  if (Shown = LIBRARY_BOOKMANAGER) or (Shown = LIBRARY_DOWNLOADED) or (Shown = LIBRARY_CACHED) then
    Exit;
  Tree := WebTree(Shown);
  // its books are a books folder's (as BookManager's are)
  Known := False;
  for I := 0 to High(FBooksTrees) do
    if SameText(FBooksTrees[I], Tree) then
      Known := True;
  if not Known then
  begin
    FBooksTrees := FBooksTrees + [Tree];
    SaveSettings;
    DebugLog('library: ' + StreamFolderName(Tree) + ' is a books folder of the library (' + Tree + ')');
  end;
  if WebListed(Tree) then
    Exit;
  Now_ := TThread.GetTickCount64;
  if not AForce and (FWebAskedAt <> 0) and (Now_ - FWebAskedAt < WEB_LOOK_MS) then
    Exit;
  FWebAskedAt := Now_;
  // its list come: its books prepared and shown (as a BookManager's come)
  StreamRefresh(Tree, StreamUpChanged);
end;

procedure TfrmMain.ShowLibraryChooser;
var
  Items: TArray<TPadMenuItem>;
  Shown: string;
  Sel: Integer;
begin
  // Android's Books folders too (zip 480)
  if FMenuMode in [MODE_MAIN, MODE_FOLDERS] then
    FLibraryFrom := FMenuMode
  else
    FLibraryFrom := MODE_START;
  FMenuMode := MODE_LIBRARIES;
  Shown := ShownLibrary;
  Items := LibraryRows(Shown, True, Sel);
  PadMenuColors;
  FPadMenu.Show('Select library', Items, Sel, '');
  DebugLog('library: Select library - ' + LibraryName(Shown) + ' shown');
end;

procedure TfrmMain.LibraryChosen(AIndex: Integer);
var
  Was, Kept: string;
  W, I: Integer;
  Known: Boolean;
begin
  Was := ShownLibrary;
  // BookManager: its books shown; the link panel (pairing, or BookManager
  // sending books) when none paired is on the network - or when it was
  // shown already (as Get books from BookManager)
  if AIndex = 0 then
  begin
    // nothing of a BookManager to show yet - none paired on the network,
    // none of its books in the library: the library shown stays until one
    // is paired (zip 560 - the owner's Big Picture run: BookManager
    // chosen, the panel cancelled, and the library was BookManager's and
    // empty from then on, the page's menu saying "BookManager")
    Known := False;
    for I := 0 to High(FRecent) do
      if SameText(StreamLibraryOf(FRecent[I].FileName), LIBRARY_BOOKMANAGER) then
        Known := True;
    // ... or a book here that BookManager's view shows (downloaded from
    // it: LibraryHides, zip 561) - counted as that library would show it
    if not Known then
    begin
      Kept := FLibraryChoice;
      FLibraryChoice := LIBRARY_BOOKMANAGER;
      Known := ShownBookCount > 0;
      FLibraryChoice := Kept;
    end;
    if (Was <> LIBRARY_BOOKMANAGER) and not BookManagerUp and not Known then
    begin
      FLibraryPending := True;
      DebugLog('library: BookManager chosen - none paired on the network and none of its books known: ' +
        LibraryName(Was) + ' stays shown until one is paired - the link panel (none paired at all: the ' +
        'link site''s first, zip 638)');
      StartPairing;
      Exit;
    end;
    FLibraryChoice := LIBRARY_BOOKMANAGER;
    SaveSettings;
    DebugLog('library: BookManager chosen');
    // shown already and chosen again: the link panel (pairing, Get books
    // from BookManager). Until zip 591 the panel came whenever no paired
    // BookManager was on the network too - the owner, 09:20: "It is
    // POSSIBLE that you already have some content from that BookManager.
    // It seems more sensible to display that library IF you have
    // downloads or cached copies ... without this tweak there is no way
    // to access cached copies". Now its library is shown (Known: it has
    // books to show); the panel is one more choosing of the row away
    if Was = LIBRARY_BOOKMANAGER then
    begin
      DebugLog('library: BookManager was shown already - the link panel');
      StartPairing;
      Exit;
    end;
    if not BookManagerUp then
      DebugLog('library: no paired BookManager on the network - its library shown with what is known of it ' +
        '(choose BookManager again for the link panel)');
    FPadMenu.Hide;
    ShowLibrary;
    Exit;
  end;
  // Downloaded: the row after the web libraries (zip 483); faded with no
  // books in it - nothing happens (zip 524: it showed the empty box again)
  if AIndex = Length(WEB_LIBRARIES) + 1 then
  begin
    if DownloadedCount = 0 then
    begin
      DebugLog('library: Downloaded has no books - its row is faded');
      Exit;
    end;
    FLibraryChoice := LIBRARY_DOWNLOADED;
    SaveSettings;
    DebugLog('library: Downloaded chosen');
    FPadMenu.Hide;
    ShowLibrary;
    Exit;
  end;
  // Cached: the row after Downloaded (zip 585); faded with no books in
  // it - nothing happens, as Downloaded's
  if AIndex = Length(WEB_LIBRARIES) + 2 then
  begin
    if CachedCount = 0 then
    begin
      DebugLog('library: Cached has no books - its row is faded');
      Exit;
    end;
    FLibraryChoice := LIBRARY_CACHED;
    SaveSettings;
    DebugLog('library: Cached chosen');
    FPadMenu.Hide;
    ShowLibrary;
    Exit;
  end;
  // Choose a books folder: the row after Cached, Android only (zip
  // 525); its books are Downloaded's - shown there once one is chosen
  // (ChooseBooksFolder)
  if BookFolderSupported and (AIndex = Length(WEB_LIBRARIES) + 3) then
  begin
    DebugLog('library: Choose a books folder');
    ChooseBooksFolder;
    Exit;
  end;
  W := AIndex - 1 + Low(WEB_LIBRARIES);
  if (W < Low(WEB_LIBRARIES)) or (W > High(WEB_LIBRARIES)) then
  begin
    LibraryChooserBack;
    Exit;
  end;
  FLibraryChoice := WEB_LIBRARIES[W].Id;
  SaveSettings;
  DebugLog('library: ' + WEB_LIBRARIES[W].Name + ' chosen');
  FPadMenu.Hide;
  WebLook(True);
  ShowLibrary;
end;

procedure TfrmMain.LibraryChooserBack;
begin
  if FLibraryFrom = MODE_MAIN then
  begin
    ShowPadMenu;
    SelectMain(MENU_LINK);
  end
  // Android's Books folders (zip 480)
  else if FLibraryFrom = MODE_FOLDERS then
    ShowFoldersMenu
  else
  begin
    FPadMenu.Hide;
    OfferBooksIfEmpty;
  end;
end;

{ --- Download book (zip 474) }

function TfrmMain.DownloadedHere(const AFile: string): Boolean;
var
  F: string;
begin
  Result := False;
  if AFile = '' then
    Exit;
  for F in FDownloads do
    if SameFileName(ExpandFileName(F), ExpandFileName(AFile)) then
      Exit(True);
end;

function TfrmMain.MayDownload(const ABook: string): Boolean;
var
  Down, Stream: Boolean;
begin
  Result := False;
  if not IsStreamName(ABook) or StreamDownloading(ABook) then
    Exit;
  StreamRights(ABook, Down, Stream);
  Result := Down and (StreamBookSize(ABook) > 0) and (BookState(ABook) = bsHere);
end;

procedure TfrmMain.DownloadBook(const ABook: string);
var
  Places: TArray<string>;
  Items: TArray<TPadMenuItem>;
  I, Sel: Integer;
  Free_: Int64;
  Near: string;
  {$IF not Defined(ANDROID)}
  Size: Int64;
  Keep, Folder, Why, Title: string;
  Targets: TArray<TStoreTarget>;
  T: TStoreTarget;
  Item: TPadMenuItem;
  {$ENDIF}
begin
  {$IF not Defined(ANDROID)}
  // THE STORAGE PLACES (zip 677 - notes/ui-design.md 3, Storage rules 1 -
  // 6): the first in their order that is on, has room under its downloads
  // limit and keeps 1 GiB free after it - its cached copies giving way;
  // none: said why. (Android keeps Download to until its own zip.)
  Size := StreamBookSize(ABook);
  // the copy the download is made from is not given way; else the open
  // book's (it is read from it)
  Keep := StreamCopyFile(ABook);
  if (Keep = '') or not FileExists(Keep) then
  begin
    Keep := '';
    if (EpubUnum1.Book <> nil) and IsStreamName(FBookFile) then
      Keep := StreamCopyFile(FBookFile);
  end;
  // DOWNLOAD TO (zip 682 - the owner 2026-12-05 14:14: "With C + D drives
  // available if I download a book I am not asked if it should go to C or
  // D"): the places that are on and have room for it; one: straight
  // there; more: asked, the first in the order chosen - one press
  Targets := StoreTargets;
  FDownloadTargets := nil;
  FDownloadPlaces := nil;
  Items := nil;
  for I := 0 to High(Targets) do
    if StorePlaceFits(Targets[I], Size, Keep, Free_, Why) then
    begin
      FDownloadTargets := FDownloadTargets + [Targets[I]];
      FDownloadPlaces := FDownloadPlaces + [Targets[I].Books];
      if Why <> '' then
        Items := Items + [TPadMenu.Item(Targets[I].Name, Why)]
      else if Free_ >= 0 then
        Items := Items + [TPadMenu.Item(Targets[I].Name, StoreText(Free_) + ' free')]
      else
        Items := Items + [TPadMenu.Item(Targets[I].Name)];
    end;
  if Length(FDownloadTargets) > 1 then
  begin
    // the place downloaded to last first, when it has room (zip 683 - the
    // owner 14:19: "If a drive has space and was the most recently
    // downloaded location then it should appear at the top of this list -
    // a sort of MRU for drives. This minimised user interaction"); the
    // others in the Storage order
    for I := 1 to High(FDownloadTargets) do
      if (FDownloadTo <> '') and SameFileName(ExcludeTrailingPathDelimiter(FDownloadTargets[I].Books),
        ExcludeTrailingPathDelimiter(FDownloadTo)) then
      begin
        T := FDownloadTargets[I];
        Delete(FDownloadTargets, I, 1);
        Insert(T, FDownloadTargets, 0);
        Folder := FDownloadPlaces[I];
        Delete(FDownloadPlaces, I, 1);
        Insert(Folder, FDownloadPlaces, 0);
        Item := Items[I];
        Delete(Items, I, 1);
        Insert(Item, Items, 0);
        Break;
      end;
    FDownloadBook := ABook;
    Items := Items + [TPadMenu.Item('Back')];
    FMenuMode := MODE_DOWNLOAD_TO;
    PadMenuColors;
    FPadMenu.Show('Download to', Items, 0, StoreText(Size) + ' - the places with room for it, the last used first');
    DebugLog(Format('download: Download to - %d places with room, %s first', [Length(FDownloadTargets),
      FDownloadTargets[0].Name]));
    Exit;
  end;
  if (Length(FDownloadTargets) = 1) and StoreChooseDownload(FDownloadTargets, Size, Keep, Folder, Why) then
  begin
    DebugLog('download: ' + BookFileName(ABook) + ' goes to ' + Folder);
    DownloadBookTo(ABook, Folder);
  end
  else
  begin
    // none: why, place by place
    StoreChooseDownload(Targets, Size, Keep, Folder, Why);
    Title := ChangeFileExt(BookFileName(ABook), '');
    I := RecentIndexOf(FRecent, ABook);
    if (I >= 0) and (FRecent[I].Title <> '') then
      Title := FRecent[I].Title;
    DebugLog(Format('download: %s not downloaded - no place has room for %s: %s', [Title, StoreText(Size),
      Why]));
    Say('No room for this book', Format('"%s" is %s. No storage place has room for it: %s.' + sLineBreak +
      sLineBreak + 'Settings > Storage says where books go and how much each place keeps. It can still be read ' +
      'from %s.', [Title, StoreText(Size), Why, StreamFolderName(ABook)]));
  end;
  Exit;
  {$ENDIF}
  // one place (a phone with no card, iOS): straight there; more (a memory
  // card, a USB drive): Download to, the last place used chosen first -
  // one OK (zip 501, owner 12:41: "as little need for user interaction as
  // possible")
  Places := OwnBooksFolders;
  if Length(Places) <= 1 then
  begin
    DownloadBookTo(ABook, FBooksFolder);
    Exit;
  end;
  FDownloadBook := ABook;
  FDownloadPlaces := Places;
  Sel := 0;
  Items := nil;
  for I := 0 to High(Places) do
  begin
    // a drive's Books folder is made at its first download: its free
    // space from the nearest folder there (zip 501 showed none)
    Near := ExcludeTrailingPathDelimiter(Places[I]);
    while (Near <> '') and (Near <> '/') and not DirectoryExists(Near) do
      Near := ExtractFileDir(Near);
    Free_ := LinkFreeSpace(Near);
    if Free_ < 0 then
      Items := Items + [TPadMenu.Item(DownloadPlaceName(Places[I]))]
    else
      Items := Items + [TPadMenu.Item(DownloadPlaceName(Places[I]), StoreText(Free_) + ' free')];
    if (FDownloadTo <> '') and SameFileName(ExcludeTrailingPathDelimiter(Places[I]),
      ExcludeTrailingPathDelimiter(FDownloadTo)) then
      Sel := I;
  end;
  Items := Items + [TPadMenu.Item('Back')];
  FMenuMode := MODE_DOWNLOAD_TO;
  PadMenuColors;
  FPadMenu.Show('Download to', Items, Sel, '');
  DebugLog(Format('download: Download to - %d places, %s first', [Length(Places), DownloadPlaceName(Places[Sel])]));
end;

procedure TfrmMain.BookDownloaded(const ATitle, AFile, AWhy: string);
begin
  if AFile = '' then
  begin
    DebugLog('download: ' + ATitle + ' - not downloaded: ' + AWhy);
    // cancelled: nothing to say (zip 514)
    if AWhy = DOWNLOAD_CANCELLED then
      Exit;
    if (FPadMenu <> nil) and not FPadMenu.Showing then
      Say('Not downloaded', Format('"%s" was not downloaded: %s.', [ATitle, AWhy]));
    Exit;
  end;
  DebugLog('download: ' + ATitle + ' is on this device - the library reads it from ' + AFile + ' from now on');
  // a copy of this reader's: This book > Remove the copy may take it
  // away again, a desktop's too (zip 648)
  if not DownloadedHere(AFile) then
  begin
    FDownloads := FDownloads + [ExpandFileName(AFile)];
    SaveSettings;
  end;
  // as a book BookManager sent: the library shows it from its file (its
  // entry moves to it - its place, index and cover with it; the open book
  // is read from where it is until it is opened again); not through
  // StreamOfferArrived since zip 491 - its log line said "BookManager sent
  // it" of a book downloaded from Public
  if LibraryShowing and not FOpening then
    ShowLibrary;
end;

procedure TfrmMain.StreamOfferArrived(const AFile: string);
begin
  DebugLog('library: ' + ExtractFileName(AFile) + ' is here now (BookManager sent it while streaming)');
  {$IF not Defined(ANDROID) and not Defined(IOS)}
  // a desktop: kept as a download is (zip 677) - in its library, counted for
  // its place's limit, and This book > Remove may take it away
  if not DownloadedHere(AFile) then
  begin
    FDownloads := FDownloads + [ExpandFileName(AFile)];
    SaveSettings;
  end;
  {$ENDIF}
  if LibraryShowing and not FOpening then
    ShowLibrary;
end;

procedure TfrmMain.LinkBookReceived(const AText: string);
begin
  // the library shows it now, behind the panel; with a book open, the
  // next time it shows
  if LibraryShowing and not FOpening then
    ShowLibrary;
end;

procedure TfrmMain.LinkBye(const AText: string);
begin
  // the call and the announcement may both come: once; and only a
  // BookManager ends the link
  if not LinkRunning or ((AText <> '') and (Pos('"', AText) > 0) and (Pos(LINK_APP_MANAGER, AText) <> 1)) then
    Exit;
  StopLink('BookManager closed (' + AText + ')');
  if (FPadMenu <> nil) and (FMenuMode = MODE_LINK) then
  begin
    FPadMenu.Hide;
    OfferBooksIfEmpty;
  end;
end;

{ --- a TV: BookManager's books streamed (zip 392) }

procedure TfrmMain.StartStreaming;
begin
  if FStreams <> nil then
    Exit;
  try
    FStreams := TReaderStreams.Create;
  except
    on E: Exception do
    begin
      DebugLog('stream: BookManager not listened for - ' + E.Message);
      Exit;
    end;
  end;
  // the finder, the look and the address watched: uReaderStreams (zip 427);
  // the library's part here
  FStreams.OnTokens := StreamTokens;
  // a BookManager renamed stays paired: found by its id (zip 649)
  FStreams.OnTokenOf := StreamTokenOf;
  FStreams.OnAdopt := StreamAdopt;
  FStreams.OnBack := StreamBack;
  // code-only linking (zip 639): a BookManager not paired - by a ticket of
  // the link site
  FStreams.OnUnpaired := StreamUnpaired;
  FStreams.OnListChanged := StreamListChanged;
  FStreams.OnUpChanged := StreamUpChanged;
  FStreams.OnLooked := StreamLooked;
  // link 2 (zip 690): a paired BookManager proves the pairing to this
  // reader's id before it is sent anything
  EnsureLinkId;
  FStreams.ReaderId := FLinkId;
  FStreams.OnProved := StreamProved;
  // link 2's calls (zip 692): signed with this reader's id - the token
  // never sent to BookManager (uStreamBook, Link-protocol 12b)
  StreamReaderId := FLinkId;
  FStreams.OnWatchNote := StreamWatchShown;
  // the link panel's (a TV's link hears through this finder)
  FStreams.OnFinderChange := LinkFinderChange;
  FStreams.OnBye := LinkBye;
  // a paired BookManager asked where it was last reached, whether its
  // announcements reach this device or not (zip 671)
  FStreams.OnKnown := StreamKnown;
  // books BookManager offers this reader while it streams (Send on its
  // Reader tab; zip 442): into the books folder, the library shown
  StreamOfferFolder := FBooksFolder;
  // whole copies of the books played, in the system's cache (Android and
  // iOS empty it when another app needs the room; zip 443)
  StreamCacheFolder := System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetCachePath, 'EpubUnum' + PathDelim +
    'Books');
  DebugLog('cache: copies of the books played kept in ' + StreamCacheFolder);
  StreamOfferReceived :=
    procedure(AFile: string)
    begin
      StreamOfferArrived(AFile);
    end;
  // offers go where downloads go (zip 677)
  PublishStoreTargets;
  FStreams.Start(FManagerHost);
  FStreams.SetKnown(FLinkHosts);
end;

procedure TfrmMain.LinkScanned(ADone, ATotal: Integer; const AFound: TArray<string>; AFinished: Boolean);
var
  Names: TArray<string>;
  F, N: string;
  I, P: Integer;
  Seen: Boolean;
begin
  // what it found counted by BookManager, not by address (the Mac and the
  // Pi answer at two each - zip 675); the BookManagers themselves are the
  // panel's rows
  Names := nil;
  for F in AFound do
  begin
    N := F;
    P := Pos(' at ', N);
    if P > 0 then
      N := Copy(N, 1, P - 1);
    Seen := False;
    for I := 0 to High(Names) do
      if SameText(Names[I], N) then
        Seen := True;
    if not Seen then
      Names := Names + [N];
  end;
  // the row's value (zip 675: the panel says no more than that)
  if not AFinished then
    FScanNote := Format('%d of %d', [ADone, ATotal])
  else if Length(Names) = 0 then
    FScanNote := 'none found'
  else
    FScanNote := Format('found %d', [Length(Names)]);
  if LinkRunning and (FMenuMode = MODE_LINK) then
    ShowLinkPanel;
end;

procedure TfrmMain.LinkManagers(out AIds, ANames: TArray<string>; out AHeard, APaired: TArray<Boolean>;
  out AHosts: TArray<string>; out APorts: TArray<Integer>);
var
  P: TLinkPeer;
  Names, Tokens: TStringList;
  I, J: Integer;
  Id, Token, Name: string;
  Seen: Boolean;
begin
  AIds := nil;
  ANames := nil;
  AHeard := nil;
  APaired := nil;
  AHosts := nil;
  APorts := nil;
  // heard now
  if FStreams <> nil then
    for P in FStreams.Finder.Peers do
    begin
      if (P.App <> LINK_APP_MANAGER) or (P.Port <= 0) or (P.Id = '') then
        Continue;
      Id := LowerCase(P.Id);
      Seen := False;
      for J := 0 to High(AIds) do
        if AIds[J] = Id then
          Seen := True;
      if Seen then
        Continue;
      AIds := AIds + [Id];
      ANames := ANames + [ServerShortName(LinkPeerShown(P))];
      AHeard := AHeard + [True];
      APaired := APaired + [StreamTokenOf(P.Id, P.Name) <> ''];
      AHosts := AHosts + [P.Host];
      APorts := APorts + [P.Port];
    end;
  // paired and not heard (their tokens still held, token=id a line)
  Names := TStringList.Create;
  Tokens := TStringList.Create;
  try
    Names.Text := FLinkNames;
    Tokens.Text := FLinkTokens;
    for I := 0 to Tokens.Count - 1 do
    begin
      Token := Tokens.Names[I];
      Id := LowerCase(Trim(Tokens.ValueFromIndex[I]));
      if (Token = '') or not LinkIsId(Id) then
        Continue;
      Seen := False;
      for J := 0 to High(AIds) do
        if AIds[J] = Id then
          Seen := True;
      if Seen then
        Continue;
      // its name as heard this run, else as last heard (or paired)
      Name := StreamFolderName(StreamTree(Id));
      if SameText(Name, 'BookManager ' + Id) and (Names.Values[Id] <> '') then
        Name := Names.Values[Id];
      AIds := AIds + [Id];
      ANames := ANames + [ServerShortName(Name)];
      AHeard := AHeard + [False];
      APaired := APaired + [True];
      AHosts := AHosts + [''];
      APorts := APorts + [0];
    end;
  finally
    Tokens.Free;
    Names.Free;
  end;
end;

function TfrmMain.LinkManagerState(const AId: string; AHeard, APaired: Boolean): string;
var
  Tree, Note: string;
begin
  if not APaired then
  begin
    if FSiteClaimed then
      Exit('not paired - pairing through your account');
    Exit('not paired');
  end;
  if not AHeard then
    Exit('paired - not on the network');
  // link 2 (zip 690): proved before anything is sent to it
  if FStreams <> nil then
  begin
    Note := FStreams.ProofNote(AId);
    if Note <> '' then
      Exit('paired - ' + Note);
  end;
  Tree := StreamTree(AId);
  if StreamReachable(Tree) then
    Result := Format('paired - %d books', [Length(StreamBooks(Tree, Note))])
  else if StreamListing(Tree) then
    Result := 'paired - getting its books'
  else
    Result := 'paired - not answering';
end;

procedure TfrmMain.StreamKnown(const AText: string);
begin
  if AText = FLinkHosts then
    Exit;
  FLinkHosts := AText;
  SaveSettings;
end;

function TfrmMain.StreamTokens: string;
begin
  Result := FLinkTokens;
end;

function TfrmMain.StreamTokenOf(const AId, AName: string): string;
var
  Lines: TStringList;
  I: Integer;
  Key: string;
begin
  Result := '';
  if (FLinkTokens = '') or (AId = '') then
    Exit;
  Key := LowerCase(AId);
  Lines := TStringList.Create;
  try
    // token=id a line; the last pairing's is the one BookManager keeps
    Lines.Text := FLinkTokens;
    for I := Lines.Count - 1 downto 0 do
      if (Lines.Names[I] <> '') and (LowerCase(Trim(Lines.ValueFromIndex[I])) = Key) then
      begin
        Result := Lines.Names[I];
        Break;
      end;
    if (Result = '') or (AName = '') then
      Exit;
    // the name it is heard by now kept (renamed - a machine renamed,
    // bookmanagerd's admin Rename - or never kept): shown while it is away
    Lines.Text := FLinkNames;
    if Lines.Values[Key] <> AName then
    begin
      if Lines.Values[Key] <> '' then
        DebugLog(Format('link: BookManager "%s" is called "%s" now (its id %s) - still paired',
          [Lines.Values[Key], AName, AId]));
      Lines.Values[Key] := AName;
      FLinkNames := Lines.Text;
      SaveSettings;
    end;
  finally
    Lines.Free;
  end;
end;

procedure TfrmMain.PairingsById(const AOldIds: string);
var
  Lines, Ids, Names, Kept: TStringList;
  I, J, Moved, Dropped: Integer;
  Token, Value, Id: string;
begin
  if FLinkTokens = '' then
    Exit;
  Lines := TStringList.Create;
  Ids := TStringList.Create;
  Names := TStringList.Create;
  Kept := TStringList.Create;
  try
    Lines.Text := FLinkTokens;
    Ids.Text := AOldIds;
    Names.Text := FLinkNames;
    Moved := 0;
    Dropped := 0;
    for I := 0 to Lines.Count - 1 do
    begin
      Token := Trim(Lines.Names[I]);
      Value := Trim(Lines.ValueFromIndex[I]);
      if (Token = '') or (Value = '') then
        Continue;
      if LinkIsId(Value) then
      begin
        Kept.Add(Token + '=' + LowerCase(Value));
        Continue;
      end;
      // a name: its id, if the old list learnt it (id=token)
      Id := '';
      for J := Ids.Count - 1 downto 0 do
        if (Ids.ValueFromIndex[J] = Token) and LinkIsId(Trim(Ids.Names[J])) then
        begin
          Id := LowerCase(Trim(Ids.Names[J]));
          Break;
        end;
      if Id = '' then
      begin
        Inc(Dropped);
        DebugLog(Format('link: the pairing with "%s" is forgotten - its id was never learnt (zip 697 keeps ' +
          'pairings by id): pair with it again', [Value]));
        Continue;
      end;
      Kept.Add(Token + '=' + Id);
      if Names.Values[Id] = '' then
        Names.Values[Id] := Value;
      Inc(Moved);
    end;
    if (Moved = 0) and (Dropped = 0) then
      Exit;
    if Kept.Count = 0 then
      FLinkTokens := ''
    else
      FLinkTokens := Kept.Text;
    FLinkNames := Names.Text;
    // (written with the next SaveSettings - the old "linkIds" is not)
    DebugLog(Format('link: pairings kept by the BookManager''s id now - %d moved over, %d forgotten', [Moved,
      Dropped]));
  finally
    Kept.Free;
    Names.Free;
    Ids.Free;
    Lines.Free;
  end;
end;

function TfrmMain.StreamAdopt(const AId, AName, AHost: string; APort: Integer; const ATree: string): Boolean;
var
  I: Integer;
  Known, Seen: Boolean;
begin
  Result := True;
  Known := False;
  for I := 0 to High(FBooksTrees) do
    if SameText(FBooksTrees[I], ATree) then
      Known := True;
  if Known then
    Exit;
  Seen := False;
  for I := 0 to High(FStreamSeen) do
    if SameText(FStreamSeen[I], AId) then
      Seen := True;
  // taken off the books folders by hand: not put back
  if Seen then
    Exit(False);
  FBooksTrees := FBooksTrees + [ATree];
  FStreamSeen := FStreamSeen + [AId];
  SaveSettings;
  DebugLog(Format('stream: %s (%s:%d) is paired - its books in the library, streamed', [AName, AHost, APort]));
end;

procedure TfrmMain.StreamBack(const ATree: string);
begin
  if FPrep <> nil then
    FPrep.Forgive(ATree);
end;

procedure TfrmMain.StreamUpChanged;
var
  T: string;
begin
  PrepList;
  // a BookManager just heard: its list is being asked for - the library
  // is shown when it comes (zip 537: it was shown twice, 0.5 s apart -
  // "its books not listed yet", then the list)
  for T in FBooksTrees do
    if IsStreamName(T) and StreamListing(T) then
    begin
      DebugLog('library: ' + BookFolderName(T) + ' heard - shown when its list comes');
      Exit;
    end;
  StreamListChanged;
end;

procedure TfrmMain.StreamLooked;
begin
  // the web library shown: its list, every minute until it answers (zip
  // 471)
  WebLook(False);
  if FStreamPending then
    StreamListChanged;
end;

procedure TfrmMain.StreamProved;
begin
  // "paired - needs updating" / "could not be checked" in the link panel;
  // the books of one proved come with its list (Look)
  LinkRefresh;
  StreamListChanged;
end;

procedure TfrmMain.StreamListChanged;
var
  Sel: Integer;
begin
  // the link panel waiting for a paired BookManager: it is here (zip 477)
  LinkCloseWhenUp;
  FStreamPending := True;
  // the books come in with the library's next showing: now when it shows
  // with nothing over it (the start menu of an empty library goes)
  if not LibraryShowing or ((FProgress <> nil) and FProgress.Active) or ScanFrameShowing then
    Exit;
  if (FPadMenu <> nil) and FPadMenu.Showing then
  begin
    if FMenuMode <> MODE_START then
      Exit;
    FPadMenu.Hide;
  end;
  FStreamPending := False;
  Sel := FCoverSel;
  ShowLibrary;
  // the remote's place kept
  if (Sel >= 0) and (Sel <= High(FCoverImages)) then
  begin
    FCoverSel := Sel;
    ShowCoverSelection;
  end;
  PrepList;
end;

procedure TfrmMain.ChooseBooksFolder;
begin
  if not BookFolderSupported then
    Exit;
  FPadMenu.Hide;
  DebugLog('books folder: the system''s folder picker');
  // a TV may have no folder picker (Android TV leaves Android's documents
  // app out on some boxes): logged, and back to where books come from
  try
    BookFolderChoose(
      procedure(const ATree: string)
      var
        I: Integer;
      begin
        if ATree = '' then
        begin
          DebugLog('books folder: none chosen');
          OfferBooksIfEmpty;
          Exit;
        end;
        // its books are the device's own: Downloaded shown (zip 525 -
        // they are in no other library)
        if not SameText(FLibraryChoice, LIBRARY_DOWNLOADED) then
        begin
          FLibraryChoice := LIBRARY_DOWNLOADED;
          SaveSettings;
          DebugLog('library: Downloaded shown - a books folder chosen');
        end;
        // a folder chosen again: once
        for I := 0 to High(FBooksTrees) do
          if SameText(FBooksTrees[I], ATree) then
          begin
            ShowLibrary;
            Exit;
          end;
        FBooksTrees := FBooksTrees + [ATree];
        SaveSettings;
        DebugLog('books folder: ' + BookFolderName(ATree) + ' (' + ATree + ')');
        // its books into the library (read one at a time, as any new books)
        ShowLibrary;
      end);
  except
    on E: Exception do
    begin
      DebugLog('books folder: no folder picker here - ' + E.ClassName + ': ' + E.Message);
      OfferBooksIfEmpty;
    end;
  end;
end;

procedure TfrmMain.ShowBooksMenu;
var
  Items: TArray<TPadMenuItem>;
  Files, More, Names, Cards: TArray<string>;
  I, J, Sel: Integer;
  Rel, Built, Foot: string;
  Have: Boolean;
begin
  FMenuMode := MODE_BOOKS;
  FBookFiles := nil;
  Files := nil;
  More := nil;
  try
    if TDirectory.Exists(FBooksFolder) then
      Files := TDirectory.GetFiles(FBooksFolder, '*.epub', TSearchOption.soAllDirectories);
  except
    on E: Exception do
      DebugLog('books folder: ' + E.Message);
  end;
  // EpubBuilder's output folder too, when it is another one
  Built := BuilderOutputFolder;
  if (Built <> '') and not SameFileName(ExcludeTrailingPathDelimiter(ExpandFileName(Built)),
    ExcludeTrailingPathDelimiter(ExpandFileName(FBooksFolder))) then
  try
    if TDirectory.Exists(Built) then
      More := TDirectory.GetFiles(Built, '*.epub', TSearchOption.soAllDirectories);
  except
    on E: Exception do
      DebugLog('EpubBuilder''s output folder: ' + E.Message);
  end
  else
    Built := '';
  // memory cards: their Books and Transcribed folders (uCards)
  Cards := CardFolders(CARD_BOOKS) + CardFolders(CARD_TRANSCRIBED);
  for I := 0 to High(Cards) do
  try
    More := More + TDirectory.GetFiles(Cards[I], '*.epub', TSearchOption.soAllDirectories);
  except
    on E: Exception do
      DebugLog('books folder: ' + Cards[I] + ': ' + E.Message);
  end;
  for I := 0 to High(More) do
  begin
    // a book in both (the books folder inside the output folder, or so)
    Have := False;
    for J := 0 to High(Files) do
      if SameFileName(ExpandFileName(Files[J]), ExpandFileName(More[I])) then
        Have := True;
    if not Have then
      Files := Files + [More[I]];
  end;
  // the name each shows: its path in the books folder; EpubBuilder's books
  // marked as such
  SetLength(Names, Length(Files));
  for I := 0 to High(Files) do
  begin
    Names[I] := '';
    // a card's: "<card>: <its path in the card's folder>"
    for J := 0 to High(Cards) do
      if Files[I].StartsWith(IncludeTrailingPathDelimiter(Cards[J])) then
        Names[I] := CardName(CardOf(Cards[J])) + ': ' +
          ChangeFileExt(ExtractRelativePath(IncludeTrailingPathDelimiter(Cards[J]), Files[I]), '');
    if Names[I] <> '' then
      Continue;
    if (Built <> '') and Files[I].StartsWith(IncludeTrailingPathDelimiter(Built)) then
      Names[I] := ChangeFileExt(ExtractRelativePath(IncludeTrailingPathDelimiter(Built), Files[I]), '')
    else
      Names[I] := ChangeFileExt(ExtractRelativePath(IncludeTrailingPathDelimiter(FBooksFolder), Files[I]), '');
  end;
  // by name, as a person reads them (sub-folders' books by their path)
  for I := 1 to High(Files) do
    for J := I downto 1 do
      if CompareText(Names[J - 1], Names[J]) > 0 then
      begin
        Rel := Names[J - 1];
        Names[J - 1] := Names[J];
        Names[J] := Rel;
        Rel := Files[J - 1];
        Files[J - 1] := Files[J];
        Files[J] := Rel;
      end
      else
        Break;
  FBookFiles := Files;
  Sel := 0;
  SetLength(Items, Length(FBookFiles));
  for I := 0 to High(FBookFiles) do
  begin
    Items[I] := TPadMenu.Item(Names[I]);
    if ((Built <> '') and FBookFiles[I].StartsWith(IncludeTrailingPathDelimiter(Built))) or
      (FBookFiles[I].Contains(PathDelim + CARD_TRANSCRIBED + PathDelim) and (CardOf(FBookFiles[I]) <> '')) then
      Items[I].Value := 'made by EpubBuilder';
    if (FBookFile <> '') and SameFileName(ExpandFileName(FBookFiles[I]), FBookFile) then
    begin
      Items[I].Value := 'open';
      Sel := I;
    end;
  end;
  if Length(Items) = 0 then
    Items := [TPadMenu.Item('No books there yet - copy EPUB files into the folder below')];
  if Built <> '' then
    DebugLog(Format('books folder: %d book(s) in %s and EpubBuilder''s output %s', [Length(FBookFiles),
      FBooksFolder, Built]))
  else
    DebugLog(Format('books folder: %d book(s) in %s', [Length(FBookFiles), FBooksFolder]));
  PadMenuColors;
  // the foot says where the books are: where to copy more
  Foot := FBooksFolder;
  if Built <> '' then
    Foot := Foot + '  +  EpubBuilder''s output';
  FPadMenu.Show('Open a book', Items, Sel, Foot);
end;

procedure TfrmMain.PadMenuChoose(Sender: TObject; AIndex: Integer);
var
  Id, Sel, K: Integer;
  // the link panel's BookManagers (zip 675)
  MgrId: string;
  LIds, LNames, LHosts: TArray<string>;
  LHeard, LPaired: TArray<Boolean>;
  LPorts: TArray<Integer>;
begin
  if AIndex < 0 then
    Exit;
  if FMenuMode = MODE_CONTROLS then
  begin
    // the Remote page's "Picture at each press" (zip 509)
    if FRemoteHelp and (AIndex = 0) then
    begin
      ToggleRemotePresses;
      Exit;
    end;
    // nothing to choose: back to the menu
    RemoteHelpEnd;
    KeysHelpEnd;
    PadPicEnd;
    ShowPadMenu;
    SelectMain(MENU_CONTROLS);
    Exit;
  end;
  // Select library (zip 471)
  if FMenuMode = MODE_LIBRARIES then
  begin
    LibraryChosen(AIndex);
    Exit;
  end;
  // Download to (zip 501)
  if FMenuMode = MODE_DOWNLOAD_TO then
  begin
    DownloadToChosen(AIndex);
    Exit;
  end;
  // Remove the copy on this device: Remove / Keep (zip 444)
  if FMenuMode = MODE_REMOVE then
  begin
    if AIndex = 0 then
      RemoveDeviceCopy
    else
    begin
      ShowPadMenu;
      SelectMain(MENU_REMOVE);
    end;
    Exit;
  end;
  // the link site's panel (zip 638): the rows as ShowSitePanel made them
  if FMenuMode = MODE_SITE then
  begin
    SiteRowChosen(AIndex);
    Exit;
  end;
  // Sign out of the link site: Sign out / Keep (zip 638)
  if FMenuMode = MODE_SIGN_OUT then
  begin
    if AIndex = 0 then
      SiteSignOut
    else
    begin
      ShowPadMenu;
      SelectMain(MENU_SIGN_OUT);
    end;
    Exit;
  end;
  // Storage, a place's page, Clear the cache here: Clear / Keep (zip 669)
  if FMenuMode = MODE_STORAGE then
  begin
    StorageChosen(AIndex);
    Exit;
  end;
  if FMenuMode = MODE_STORE_PLACE then
  begin
    StorePlaceChosen(AIndex);
    Exit;
  end;
  if FMenuMode = MODE_STORE_OTHERS then
  begin
    StoreOthersChosen(AIndex);
    Exit;
  end;
  if FMenuMode = MODE_MOVE_TO then
  begin
    MoveToChosen(AIndex);
    Exit;
  end;
  if FMenuMode = MODE_STORE_CLEAR then
  begin
    if AIndex = 0 then
      ClearStoreCache(FStorePlace)
    else
      ShowStorePlace(FStorePlace, PLACE_ROW_CLEAR);
    Exit;
  end;
  if FMenuMode = MODE_LINK then
  begin
    // the rows as ShowLinkPanel made them (FLinkRows)
    if AIndex > High(FLinkRows) then
      Exit;
    case FLinkRows[AIndex] of
      LINK_ROW_ADDRESS:
        // Look on this network, or Stop looking (zip 673 - every reader;
        // the typed address of zips 437 - 672 went)
        if FStreams <> nil then
        begin
          if FStreams.Scanning then
            FStreams.StopScan
          else
          begin
            FScanNote := 'starting';
            FStreams.Scan(LinkScanned);
          end;
          ShowLinkPanel;
        end;
      LINK_ROW_REFUSE:
        begin
          // Refuse: BookManager is told, the link stays
          if FReaderLink <> nil then
            FReaderLink.Refuse;
          ShowLinkPanel;
        end;
      LINK_ROW_CANCEL:
        // Cancel: back to where books come from
        LinkCancel;
      // a BookManager's row (zip 675): one not paired opens its box (in an
      // account its ticket is tried again at once); a paired one not
      // answering is asked again
      LINK_ROW_MANAGER, LINK_ROW_TICKET:
        begin
          MgrId := FLinkRowIds[AIndex];
          LinkManagers(LIds, LNames, LHeard, LPaired, LHosts, LPorts);
          for K := 0 to High(LIds) do
            if SameText(LIds[K], MgrId) then
            begin
              if LPaired[K] then
              begin
                if FStreams <> nil then
                  FStreams.Look(True);
              end
              else
              begin
                FLinkPairId := MgrId;
                if FSiteClaimed and LHeard[K] then
                begin
                  if FTicketTried <> nil then
                    FTicketTried.Remove(MgrId);
                  FTicketNote := '';
                  StreamUnpaired(MgrId, LNames[K], LHosts[K], LPorts[K]);
                end;
              end;
            end;
          ShowLinkPanel;
        end;
      LINK_ROW_SITE:
        begin
          // the link site's code (as a first pairing's); its Cancel comes
          // back here
          FLinkPairId := '';
          StartSitePairing(MODE_LINK);
        end;
      LINK_ROW_BACK:
        begin
          FLinkPairId := '';
          ShowLinkPanel;
        end;
    else
      // Done: the link ends - as Done once something happened, else as
      // Cancel (zip 675: never faded - the panel's only way out)
      if (FReaderLink <> nil) and FReaderLink.Active then
        LinkDone('Done')
      else
        LinkCancel;
    end;
    Exit;
  end;
  // the empty library's box: Select library's rows (zip 524)
  if FMenuMode = MODE_START then
  begin
    LibraryChosen(AIndex);
    Exit;
  end;
  if FMenuMode = MODE_FOLDERS then
  begin
    if AIndex <= High(FBooksTrees) then
      ShowFolder(AIndex)
    else if AIndex = Length(FBooksTrees) then
      ChooseBooksFolder
    else if AIndex = Length(FBooksTrees) + 1 then
      // Select library (zip 480 - Get books from BookManager before); its
      // Back comes here
      ShowLibraryChooser
    else
    begin
      FPadMenu.Hide;
      OfferBooksIfEmpty;
    end;
    Exit;
  end;
  if FMenuMode = MODE_FOLDER then
  begin
    if AIndex = 0 then
    begin
      FPadMenu.Hide;
      RemoveBooksFolder(FFolderShown);
    end
    else
      ShowFoldersMenu;
    Exit;
  end;
  if FMenuMode = MODE_ABOUT then
  begin
    if AIndex = ABOUT_LICENCES then
      ShowLicencesMenu(0)
    else
    begin
      FPadMenu.Hide;
      OfferBooksIfEmpty;
    end;
    Exit;
  end;
  if FMenuMode = MODE_LICENCES then
  begin
    if AIndex <= High(FLicences) then
      ShowLicence(AIndex, 0)
    else
      ShowAbout;
    Exit;
  end;
  if FMenuMode = MODE_LICENCE then
  begin
    if (Length(FLicencePages) > 1) and (AIndex = 0) then
      ShowLicence(FLicence, (FLicencePage + 1) mod Length(FLicencePages))
    else
      ShowLicencesMenu(FLicence);
    Exit;
  end;
  if FMenuMode = MODE_NOTE then
  begin
    // OK: back to the library's offer when it is still empty
    FPadMenu.Hide;
    OfferBooksIfEmpty;
    Exit;
  end;
  if FMenuMode = MODE_BOOKS then
  begin
    if AIndex > High(FBookFiles) then
    begin
      // "no books there": back to the menu
      ShowPadMenu;
      SelectMain(MENU_OPEN);
      Exit;
    end;
    FPadMenu.Hide;
    // later, not inside the pad's timer (opening takes a while)
    TThread.ForceQueue(nil,
      procedure
      begin
        OpenBook(FBookFiles[AIndex]);
      end);
    Exit;
  end;
  // Reading mode's list (zip 705): a mode, or Recall's list
  if FMenuMode = MODE_READ_MODES then
  begin
    if AIndex = 3 then
      ShowRecall
    else if (AIndex >= 0) and (AIndex <= 2) then
    begin
      FPadMenu.Hide;
      SetReadMode(AIndex);
    end
    else
      FPadMenu.Hide;
    Exit;
  end;
  // Recall's list: that bookmark's clip, played (Bedtime stays as it is)
  if FMenuMode = MODE_RECALL then
  begin
    FPadMenu.Hide;
    if (AIndex >= 0) and (AIndex <= High(FRecallClips)) and (EpubUnum1.Book <> nil) then
    begin
      DebugLog(Format('bedtime: Recall - back to clip %d', [FRecallClips[AIndex]]));
      GoClip(FRecallClips[AIndex]);
      if not FPlaying then
        btnPlayClick(nil);
    end;
    Exit;
  end;
  if FMenuMode = MODE_CONTENTS then
  begin
    FPadMenu.Hide;
    if AIndex >= lbToc.Count then
      Exit;
    // the panel's own change does the going there
    if lbToc.ItemIndex = AIndex then
      lbTocChange(nil)
    else
      lbToc.ItemIndex := AIndex;
    Exit;
  end;
  // the row's id (the library's menu leaves rows out: zip 447); a row
  // that means nothing here: nothing (zip 396)
  Id := MainRowId(AIndex);
  if (Id < 0) or MenuRowOff(Id) then
    Exit;
  // a submenu's row: its list; its Back: the menu before (zip 587)
  if IsSubMenu(Id) then
  begin
    FSubRow := Id + 1;
    ShowPadMenu;
    Exit;
  end;
  if Id = MENU_BACK then
  begin
    SubMenuBack;
    Exit;
  end;
  case Id of
    // Play / Pause (zip 513): the menu closed, the book played or paused
    MENU_PLAY:
      begin
        FPadMenu.Hide;
        btnPlayClick(nil);
      end;
    MENU_OPEN_BOOK:
      if (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
      begin
        Sel := FCoverImages[FCoverSel].Tag;
        FPadMenu.Hide;
        OpenCover(Sel);
      end;
    MENU_RESUME:
      begin
        FPadMenu.Hide;
        if LibraryShowing and (EpubUnum1.Book <> nil) then
          HideLibrary;
        OfferBooksIfEmpty;
      end;
    MENU_OPEN:
      if BookFolderSupported then
        ShowFoldersMenu
      else
        ShowBooksMenu;
    MENU_LINK:
      // Select library (zip 471; Android zip 480, the desktops zip 484)
      ShowLibraryChooser;
    MENU_LIBRARY:
      begin
        FPadMenu.Hide;
        if not LibraryShowing then
          ShowLibrary;
      end;
    MENU_SORT:
      // a tap on the value's arrow back: a step back (zip 421)
      if FPadMenu.TapBack then
        PadMenuStep(-1)
      else
      begin
        // a tap (or Select) is a step - the menu stays, the library behind
        // it is in the new order
        if FLibrarySort = High(TLibrarySort) then
          SetLibrarySort(Low(TLibrarySort))
        else
          SetLibrarySort(Succ(FLibrarySort));
        // the library made again is in front: the menu over it again
        ShowPadMenu;
        SelectMain(MENU_SORT);
      end;
    // the library's columns: a step, back by the value's arrow back (as
    // Library order); the menu stays, the library behind it laid out anew
    MENU_COLUMNS:
      begin
        if FPadMenu.TapBack then
          StepLibColumns(-1)
        else
          StepLibColumns(1);
        SetMainValue(MENU_COLUMNS);
      end;
    // the page's font: a step, as Columns
    MENU_FONT:
      begin
        if FPadMenu.TapBack then
          StepReadFont(-1)
        else
          StepReadFont(1);
        SetMainValue(MENU_FONT);
      end;
    MENU_BIG_BOOK:
      begin
        FLibPlain := not FLibPlain;
        if FLibPlain then
          DebugLog('library: Current book larger - Off')
        else
          DebugLog('library: Current book larger - On');
        SaveSettings;
        if LibraryShowing then
          LayoutLibrary;
        SetMainValue(MENU_BIG_BOOK);
      end;
    MENU_UNAVAILABLE:
      begin
        // On / Off - the menu stays, the library behind it made again
        FHideUnavailable := not FHideUnavailable;
        if FHideUnavailable then
          DebugLog('library: Show unavailable books - Off')
        else
          DebugLog('library: Show unavailable books - On');
        SaveSettings;
        if LibraryShowing then
          RedrawLibrary;
        ShowPadMenu;
        SelectMain(MENU_UNAVAILABLE);
      end;
    MENU_CONTENTS:
      if (EpubUnum1.Book <> nil) and not LibraryShowing then
        ShowContentsMenu;
    MENU_SIZE, MENU_SPEED:
      // a value: left / right change it; choosing it closes the menu.
      // By touch there is no left / right: a tap is a step
      if TouchBuild then
        TouchMenuStep(Id, IfThen(FPadMenu.TapBack, -1, 1))
      else
        FPadMenu.Hide;
    MENU_DARK:
      begin
        btnDarkClick(nil);
        // the box in the new colours
        ShowPadMenu;
        SelectMain(MENU_DARK);
      end;
    MENU_HIGHLIGHT:
      // a tap (or Select) is a step - the menu stays; on the value's arrow
      // back a step back (zip 421)
      StepHighlight(IfThen(FPadMenu.TapBack, -1, 1));
    MENU_HIGH_TYPE:
      if FHighUnit <> huWord then
      begin
        SetHighlight(FHighUnit, not FHighTrailing, FHighWord);
        SetMainValue(MENU_HIGH_TYPE);
      end;
    MENU_HIGH_WORD:
      if FHighUnit <> huWord then
      begin
        SetHighlight(FHighUnit, FHighTrailing, not FHighWord);
        SetMainValue(MENU_HIGH_WORD);
      end;
    MENU_BACKGROUND:
      begin
        SetPlayBackground(not FPlayBackground);
        SetMainValue(MENU_BACKGROUND);
      end;
    MENU_LEARN:
      if (EpubUnum1.Book <> nil) and not LibraryShowing then
        ShowReadModes;
    MENU_CONTROLS: ShowControlsMenu;
    // code-only linking (zip 638): what it does, Sign out / Keep
    MENU_SIGN_OUT:
      if not MenuRowOff(MENU_SIGN_OUT) then
        ShowSignOut;
    // Storage: its page (zip 669; Book indexes - the store's size, stepped
    // as this row was - is a row there)
    MENU_STORE: ShowStoragePage(0);
    MENU_COVER:
      begin
        FPadMenu.Hide;
        ShowCoverChoice(MenuBook);
      end;
    MENU_REMOVE:
      if not MenuRowOff(MENU_REMOVE) then
        AskRemoveCopy;
    MENU_DOWNLOAD:
      if not MenuRowOff(MENU_DOWNLOAD) then
        DownloadBook(MenuBook);
    MENU_MOVE:
      if not MenuRowOff(MENU_MOVE) then
        ShowMoveTo;
    MENU_ABOUT: ShowAbout;
    MENU_EXIT:
      begin
        FPadMenu.Hide;
        // later, not inside the pad's timer (FormClose frees the pad)
        TThread.ForceQueue(nil,
          procedure
          begin
            Close;
          end);
      end;
  end;
end;

procedure TfrmMain.PadMenuClose(Sender: TObject);
begin
  // a tap beside the box: "No books yet" stays (without a book there is
  // nothing behind it; owner, zip 345: "you should have to load a book");
  // the link panel too (Done ends the link)
  if FMenuMode in [MODE_START, MODE_LINK, MODE_SITE] then
    Exit;
  // a submenu: the menu it was opened from (zip 588 - stack-like)
  if (FMenuMode = MODE_MAIN) and (FSubRow > 0) then
  begin
    SubMenuBack;
    Exit;
  end;
  FPadMenu.Hide;
  OfferBooksIfEmpty;
end;

procedure TfrmMain.PadMenuStep(ADelta: Integer);
var
  Id: Integer;
begin
  // the Remote page's "Picture at each press": left / right turn it
  // over too (zip 509)
  if (FMenuMode = MODE_CONTROLS) and FRemoteHelp and (FPadMenu.Selected = 0) then
  begin
    ToggleRemotePresses;
    Exit;
  end;
  // Storage (zip 669): Book indexes' size; a place's on / off and limits
  if FMenuMode = MODE_STORAGE then
  begin
    if (FPadMenu.Selected >= 0) and (FPadMenu.Selected <= High(FStoreRows)) and
      (FStoreRows[FPadMenu.Selected] = STORE_ROW_INDEXES) then
      StepStore(ADelta);
    Exit;
  end;
  if FMenuMode = MODE_STORE_PLACE then
  begin
    StorePlaceStep(ADelta);
    Exit;
  end;
  if FMenuMode <> MODE_MAIN then
    Exit;
  Id := MainRowId(FPadMenu.Selected);
  case Id of
    MENU_SIZE:
      if ADelta < 0 then
        btnSmallerClick(nil)
      else
        btnLargerClick(nil);
    MENU_SPEED:
      tbSpeed.Value := tbSpeed.Value + ADelta * SPEED_STEP;
    MENU_HIGHLIGHT:
      begin
        StepHighlight(ADelta);
        Exit;
      end;
    MENU_HIGH_TYPE:
      if FHighUnit <> huWord then
        SetHighlight(FHighUnit, not FHighTrailing, FHighWord);
    MENU_BACKGROUND:
      SetPlayBackground(not FPlayBackground);
    // Storage opens a page: left / right do nothing on it (zip 669)
    MENU_STORE:
      Exit;
    MENU_COLUMNS:
      StepLibColumns(ADelta);
    MENU_FONT:
      StepReadFont(ADelta);
    MENU_SORT:
      begin
        SetLibrarySort(TLibrarySort((Ord(FLibrarySort) + ADelta + Ord(High(TLibrarySort)) + 1) mod
          (Ord(High(TLibrarySort)) + 1)));
        // the library made again is in front: the menu over it again
        ShowPadMenu;
        SelectMain(MENU_SORT);
        Exit;
      end;
  else
    Exit;
  end;
  SetMainValue(Id);
end;

procedure TfrmMain.MoveCover(ADX, ADY: Integer);
var
  I, Best: Integer;
  C, D: TPointF;
  Along, Across, Score, BestScore: Single;
begin
  if Length(FCoverImages) = 0 then
    Exit;
  // the first press: the open book's cover (the first, large one)
  if (FCoverSel < 0) or (FCoverSel > High(FCoverImages)) or ((ADX = 0) and (ADY = 0)) then
  begin
    if (FCoverSel < 0) or (FCoverSel > High(FCoverImages)) then
      FCoverSel := 0;
    ShowCoverSelection;
    Exit;
  end;
  C := FCoverImages[FCoverSel].BoundsRect.CenterPoint;
  Best := -1;
  BestScore := 0;
  for I := 0 to High(FCoverImages) do
  begin
    if I = FCoverSel then
      Continue;
    D := FCoverImages[I].BoundsRect.CenterPoint - C;
    // how far that way, and how far off it
    Along := D.X * ADX + D.Y * ADY;
    Across := Abs(D.X * ADY) + Abs(D.Y * ADX);
    if Along <= 1 then
      Continue;
    Score := Along + 2 * Across;
    if (Best < 0) or (Score < BestScore) then
    begin
      Best := I;
      BestScore := Score;
    end;
  end;
  if Best >= 0 then
  begin
    FCoverSel := Best;
    // the selected book may be opened next: the background takes it first
    // (owner, 2026-11-27 13:53)
    PrepList;
  end;
  ShowCoverSelection;
end;

procedure TfrmMain.ShowCoverSelection;
var
  R: TRectF;
  Top, ViewH: Single;
begin
  if recCoverSel = nil then
  begin
    recCoverSel := TRectangle.Create(Self);
    // with the covers in the scroll box (a phone, a TV) the frame is in it
    // too: it moves with them (zip 387 - it stayed put over recLibrary)
    if FLibScroll <> nil then
      recCoverSel.Parent := FLibScroll
    else
      recCoverSel.Parent := recLibrary;
    recCoverSel.Fill.Kind := TBrushKind.None;
    recCoverSel.Stroke.Thickness := 6;
    recCoverSel.HitTest := False;
  end;
  if not LibraryShowing or (FCoverSel < 0) or (FCoverSel > High(FCoverImages)) then
  begin
    recCoverSel.Visible := False;
    Exit;
  end;
  R := FCoverImages[FCoverSel].BoundsRect;
  R.Inflate(4, 4);
  recCoverSel.Stroke.Color := COVER_SEL_COLOR;
  recCoverSel.BoundsRect := R;
  recCoverSel.Visible := True;
  recCoverSel.BringToFront;
  // the scroll box follows the selection (owner, 2026-11-27 12:56: "The
  // library needs to scroll based on where the highlight for current book
  // is" - past 18 books the rows below the window never came into view):
  // just enough to show the whole cover and its frame, a gap round it
  if FLibScroll <> nil then
  begin
    Top := FLibScroll.ViewportPosition.Y;
    ViewH := FLibScroll.Height;
    if R.Top - COVER_GAP < Top then
      Top := R.Top - COVER_GAP
    else if R.Bottom + COVER_GAP > Top + ViewH then
      Top := R.Bottom + COVER_GAP - ViewH;
    Top := Max(0, Top);
    if not SameValue(Top, FLibScroll.ViewportPosition.Y, 0.5) then
      FLibScroll.ViewportPosition := PointF(FLibScroll.ViewportPosition.X, Top);
  end;
end;

procedure TfrmMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // each step logged: the Mac reader hung here once (2026-11-18), the
  // log ending after StopPlaying
  DebugLog('closing');
  if tmPad <> nil then
    tmPad.Enabled := False;
  // the link site: an answer still on its way is dropped (zip 638)
  GSiteGone := True;
  if tmSite <> nil then
    tmSite.Enabled := False;
  if tmClock <> nil then
    tmClock.Enabled := False;
  FreeAndNil(FPad);
  // the link: no more announcing, no more uploads
  StopLink('closing');
  // a TV: no more hearing the BookManagers (zip 392)
  FreeAndNil(FStreams);
  // the background preparation: no more books (its job is not waited for;
  // what it writes appears whole or not at all)
  if FPrep <> nil then
    FPrep.Shutdown;
  StopPlaying;
  // where the reader left off, and the settings
  RememberBook;
  SaveSettings;
  DebugLog('closing: place and settings saved');
  FreeAndNil(FUnitLayout);
  // the books folders' set (zip 485: a desktop lists Public's books since
  // zip 484 - FastMM reported it at the end: TDictionary<string,Boolean>
  // and its two keys)
  FreeAndNil(FFolderBookSet);
  FreeAndNil(FTicketTried);
  FreeAndNil(FPlayer);
  DebugLog('closing: sound player freed');
  try
    if TDirectory.Exists(FAudioFolder) then
      TDirectory.Delete(FAudioFolder, True);
  except
    // a file still held by the player: left for the system's temp cleanup
  end;
  DebugLog('closing: done (the program ends next)');
end;

procedure TfrmMain.FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
{$IFDEF MACOS}
var
  Esc: Boolean;
{$ENDIF}
begin
  // (Esc only on macOS - elsewhere its value was never used, a hint: zip 634)
  {$IFDEF MACOS}
  Esc := Key = vkEscape;
  try
  {$ENDIF}
    KeyDownDo(Sender, Key, KeyChar, Shift);
  {$IFDEF MACOS}
  finally
    // macOS, Big Picture: Esc is never passed on - a key the form does not
    // take goes to Cocoa, whose answer to Esc in a full screen window is
    // to leave full screen (the Mac's log of 2026-12-03 12:53:17; the
    // owner: "On Mac can we stop ESC leaving full screen?"). Zip 603.
    if Esc and PAD_FULL_AGAIN and SteamBigPicture then
    begin
      Key := 0;
      KeyChar := #0;
    end;
  end;
  {$ENDIF}
end;

procedure TfrmMain.KeyDownDo(Sender: TObject; var Key: Word; var KeyChar: WideChar; Shift: TShiftState);
var
  SystemBack: Boolean;
begin
  // the system's Back (a phone's, a TV remote's): not a keyboard - the
  // menus' foot stays without keys for it (zip 454)
  SystemBack := Key = vkHardwareBack;
  // a book opening ("Opening book" over the window): no key does anything
  // until it is open (a second open, the menu, Back half-way through)
  if ((FProgress <> nil) and FProgress.Active) or ScanFrameShowing then
  begin
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // a TV: a held key's repeat, or a key again just after it came up, is
  // not a press (zip 394)
  if FTV and TvKeyIgnored(Key) then
  begin
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // the move's box (zip 685 - as the pad, PadPress): Enter, Space, Esc or
  // Back is its Cancel; no other key reaches what is under it
  if (FMoveFrame <> nil) and FMoveFrame.Active then
  begin
    if (Key = vkReturn) or (KeyChar = ' ') or (Key = vkEscape) or (Key = vkHardwareBack) then
      MoveCancelClick(nil);
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // the download's dialog (zip 514): OK is its Cancel; Back hides it (the
  // download goes on, the bar at the foot shows it); no other key reaches
  // what is under it
  if (FDownFrame <> nil) and FDownFrame.Active then
  begin
    if (Key = vkReturn) or (KeyChar = ' ') then
      FDownFrame.Cancel
    else if (Key = vkHardwareBack) or (Key = vkEscape) then
      DownDialogHide('its dialog hidden - the bar at the foot shows it');
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // Bedtime (zip 705): on the page every key is only a possible bookmark;
  // the menu's key opens the menu - a TV's OK held as long as in the
  // library (tmOkHold) too: the Shield's remote has no Menu key of its own
  if BedtimeOnPage then
  begin
    if FTV and (Key = vkReturn) and (tmOkHold <> nil) then
    begin
      BedMark('remote: OK');
      FOkWaiting := True;
      tmOkHold.Enabled := False;
      tmOkHold.Enabled := True;
    end
    else
    begin
      BedMark(Format('key %d', [Key]));
      if (Key = vkMenu) or (Key = vkApps) or SameText(ReaderMenuKeyAction(Key, KeyChar), 'Menu') then
        ShowPadMenu;
    end;
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // a TV: the remote's D-pad, OK, Menu and Play / Pause are the pad's
  // buttons (Back below, as on a phone)
  if FTV and (Key <> vkHardwareBack) and not ((edFind <> nil) and edFind.IsFocused) and
    TvKey(Key, KeyChar) then
  begin
    RemotePressed(Key);
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // Ctrl+F, F3 / Shift+F3 work anywhere
  if (ssCtrl in Shift) and ((KeyChar = 'f') or (KeyChar = 'F') or (Key = Ord('F'))) then
  begin
    miFindClick(nil);
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  if Key = vkF3 then
  begin
    if ssShift in Shift then
      miFindPreviousClick(nil)
    else
      miFindNextClick(nil);
    Key := 0;
    Exit;
  end;
  // ANY key makes the keyboard the control method (zip 578, the owner:
  // "The last used control method should be deemed the current control
  // method") - until 578 only a key in a menu did. Not the system's Back,
  // not a TV's remote (its keys are the remote's buttons)
  if not SystemBack and not FTV then
    SetPadKeys(True);
  // typing in the find box is text, not the reader's keys (P, D, L, R ...)
  if (edFind <> nil) and edFind.IsFocused then
    Exit;
  // Android's Back: out of the menu; from the library to the open book;
  // from the book to the library. Not taken in the library with no book
  // open: the system then leaves the app, as Back does everywhere
  if Key = vkHardwareBack then
  begin
    if FTV then
      RemotePressed(Key);
    // the cover chooser: closed (zip 524 - with no book open a TV's Back
    // did nothing there; with one, Back went to the page behind it)
    if (FCoverPick <> nil) and FCoverPick.Showing then
    begin
      FCoverPick.Hide;
      DebugLog('cover: the chooser closed - Back');
      Key := 0;
      Exit;
    end;
    // "No books yet": Back leaves the app, as with an empty library - not
    // on a TV: its Exit does (below)
    if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_START) then
    begin
      if FTV then
        Key := 0;
      Exit;
    end;
    // a TV: Back in the library does nothing - never back to the book
    // (Back never toggles: page -> library -> page ... did; owner 11:41,
    // zip 385) and NOT out of the app either: the menu's Exit is the way
    // out (owner 2026-11-27 20:52: "Holding the back button down causes
    // the app to quit. It would be better if you had to do this by menu
    // option" - zip 385 left the app there, Android TV's rule)
    if FTV and LibraryShowing and not ((FPadMenu <> nil) and FPadMenu.Showing) and
      not ((FCoverPick <> nil) and FCoverPick.Showing) then
    begin
      Key := 0;
      Exit;
    end;
    if ((FPadMenu <> nil) and FPadMenu.Showing) or (LibraryShowing and (EpubUnum1.Book <> nil)) then
      Key := vkEscape
    else if (EpubUnum1.Book <> nil) and not LibraryShowing then
    begin
      ShowLibrary;
      Key := 0;
      Exit;
    end
    else
    begin
      // the system's: it leaves the app - not on a TV (zip 395)
      if FTV then
        Key := 0;
      Exit;
    end;
  end;
  // the pad's menu with the keyboard too: arrows, Enter, Esc
  if (FPadMenu <> nil) and FPadMenu.Showing then
  begin
    // the menu's foot names the keys now (not for the system's Back)
    if not SystemBack then
      SetPadKeys(True);
    case Key of
      vkUp: PadPress(PAD_UP);
      vkDown: PadPress(PAD_DOWN);
      vkLeft: PadPress(PAD_LEFT);
      vkRight: PadPress(PAD_RIGHT);
      vkReturn: PadPress(PAD_PLAY);
      // Backspace is the pad's B (zip 602); Esc goes back too
      vkBack, vkEscape: PadPress(PAD_BACK);
      // Tab is Select / View (zip 603)
      vkTab: PadPress(PAD_LIBRARY);
    end;
    Key := 0;
    KeyChar := #0;
    Exit;
  end;
  // Esc on the page: the pad's menu (in Big Picture the menu bar is not
  // there - this is the way to Library, Contents and Exit)
  // ... and in the library (zip 601): since zip 577 Esc did NOTHING there
  // (it had gone back to the open book - the owner: "disable those as
  // well"), which left a keyboard no way to the library's menu at all
  // (the owner, 2026-12-03 19:08: "How do you open the menu via the
  // keyboard on a library page?"). Esc is the menu everywhere now; in a
  // menu it is Back.
  if (Key = vkEscape) and (FPadMenu <> nil) then
  begin
    ShowPadMenu;
    Key := 0;
    Exit;
  end;
  // THE KEYBOARD IS THE PAD (zip 602, the owner: "ESC = This Menu, make
  // <Enter> = [A] and <BackSpace> = [B]. Arrow Keys already = DPad"; and
  // "What key = Select Library"): on a page Enter is Play / Pause and
  // Backspace the library; in the library Enter opens the cover chosen
  // and Backspace does what B does there (nothing); Tab is Select / View
  // (zip 603: "Make [Tab] = Select Library as this way all stick
  // functions have a non-char key replicating their press. I'm not sure
  // about F5/F6 though as some machines (Mac/Laptops) map these to media
  // controls by default so leave those out" - 602's F5 and F6 are gone
  // from here; EpubBuilder's own F5 / F6 are its table's, not changed)
  if not (ssCtrl in Shift) and not (ssAlt in Shift) and (FPadMenu <> nil) then
    case Key of
      vkReturn, vkBack, vkTab:
        begin
          case Key of
            vkReturn: PadPress(PAD_PLAY);
            vkBack: PadPress(PAD_BACK);
          else
            PadPress(PAD_LIBRARY);
          end;
          Key := 0;
          KeyChar := #0;
          Exit;
        end;
    end;
  // THE ARROWS ARE THE D-PAD (zip 579, the owner: "When reading they
  // should do what the dpad does"): on a page the paragraph before /
  // after and the sentence before / after, the reading with them
  // (PadPress - a book with no sound: the text a little, a page); in the
  // library the cover chosen, Enter opens it. In a menu they were the
  // menu's already (above)
  if not (ssCtrl in Shift) and not (ssAlt in Shift) then
    case Key of
      vkUp, vkDown, vkLeft, vkRight:
        begin
          case Key of
            vkUp: PadPress(PAD_UP);
            vkDown: PadPress(PAD_DOWN);
            vkLeft: PadPress(PAD_LEFT);
          else
            PadPress(PAD_RIGHT);
          end;
          Key := 0;
          KeyChar := #0;
          Exit;
        end;
    end;
  // the library: the reader's keys (P, D, L, [ ] ...) wait for the page;
  // Ctrl+O still opens a book
  if LibraryShowing and not ((ssCtrl in Shift) and ((KeyChar = 'o') or (KeyChar = 'O') or (Key = Ord('O')))) then
    Exit;
  // THE PAGE'S KEYS ARE THE PAD'S AND NO OTHERS (zip 607, the owner:
  // "In Book Arrows = DPad (which is good) but there's no Prev/Next
  // Chapter - bind these to PgUp/PgDn / There should be no other
  // bindings in-page other than those specified"): Enter, Backspace, the
  // arrows, Esc and Tab above; Page Up / Page Down the chapter before /
  // after (the tool bar's two buttons - a pad has none for it). GONE
  // from here: P, Space, Home, End, D, L, R, [ and ] - the menu has what
  // they did. The window's own commands with Ctrl are left (Ctrl+O,
  // Ctrl+F and F3 above, Ctrl+Plus / Ctrl+Minus): its menu bar's, not
  // the page's - none is pressed by accident.
  // Home (19:52: "bind that to start of book (as we define it - 1st
  // spoken word)"): NarrationStartClip
  case Key of
    // End (19:54: "[End] is free - pointless making it jump to end ...
    // Chapter List maybe"): the Contents - the menu's own list, one key
    // from the page; Back from it is the menu, on Contents
    vkPrior, vkNext, vkHome, vkEnd:
      begin
        if not (ssCtrl in Shift) and not (ssAlt in Shift) and (EpubUnum1.Book <> nil) then
        begin
          if Key = vkPrior then
            btnPrevClick(nil)
          else if Key = vkNext then
            btnNextClick(nil)
          else if Key = vkEnd then
          begin
            if FPadMenu <> nil then
            begin
              DebugLog('key: End - the Contents');
              ShowContentsMenu;
            end;
          end
          else if NarrationStartClip >= 0 then
          begin
            DebugLog(Format('key: Home - the start of the book, clip %d', [NarrationStartClip]));
            FLearnFirst := -1;
            GoClip(NarrationStartClip);
          end
          else
          begin
            // no sound: its first chapter (zip 610)
            DebugLog('key: Home - the start of the book (no sound: its first chapter)');
            FTextWord := -1;
            if Length(FChapterWord) > 0 then
              GoChapter(0);
          end;
        end;
        Key := 0;
        Exit;
      end;
  end;
  if (ssCtrl in Shift) and ((KeyChar = 'o') or (KeyChar = 'O') or (Key = Ord('O'))) then
  begin
    btnOpenClick(nil);
    Key := 0;
    KeyChar := #0;
  end
  else if (ssCtrl in Shift) and ((KeyChar = '+') or (KeyChar = '=')) then
  begin
    btnLargerClick(nil);
    KeyChar := #0;
  end
  else if (ssCtrl in Shift) and (KeyChar = '-') then
  begin
    btnSmallerClick(nil);
    KeyChar := #0;
  end;
end;

procedure TfrmMain.tbSpeedChange(Sender: TObject);
var
  V: Double;
begin
  // to the slider's steps (a drag gives any value)
  V := EnsureRange(Round(tbSpeed.Value / SPEED_STEP) * SPEED_STEP, SPEED_MIN, SPEED_MAX);
  lblSpeed.Text := FormatFloat('0.0', V) + 'x';
  // the label follows at once; the player when the slider rests
  FPendingSpeed := V;
  tmSpeed.Enabled := False;
  tmSpeed.Enabled := True;
end;

procedure TfrmMain.tmSpeedTimer(Sender: TObject);
begin
  tmSpeed.Enabled := False;
  if FPlayer = nil then
    Exit;
  try
    FPlayer.Speed := FPendingSpeed;
  except
    on E: Exception do
    begin
      // no avfilter (avfilter-11 / swscale-9 missing): 1x only
      FSoundNote := E.Message;
      tbSpeed.OnChange := nil;
      tbSpeed.Value := 1;
      tbSpeed.OnChange := tbSpeedChange;
      FPendingSpeed := 1;
      lblSpeed.Text := '1.0x';
      UpdateControls;
    end;
  end;
end;

procedure TfrmMain.lblSpeedClick(Sender: TObject);
begin
  tbSpeed.Value := 1;
end;

procedure TfrmMain.OpenBook(const AFileName: string);
var
  Ticket, PDoc, PWord, K: Integer;
  Name, Path: string;
  Staged: Boolean;
begin
  DebugLog('open: ' + AFileName);
  StopPlaying;
  // the reading mode is never kept (zip 705): another book is Normal
  if FBedtime then
  begin
    FBedtime := False;
    DebugLog('bedtime: off - a book opened');
  end;
  // the book being left: its position kept
  RememberBook;
  FFindQuery := '';
  FFindHits := nil;
  FFindIndex := -1;
  if lblFind <> nil then
    lblFind.Text := '';
  FBookFile := '';
  FOpenWithNote := '';
  FAudioPath := '';
  FClip := -1;
  FTextWord := -1;
  FSeekClip := -1;
  FLearnFirst := -1;
  FLearnLast := -1;
  FreeAndNil(FUnitLayout);
  FUnitDoc := -1;
  FHiUnit := -1;
  FChapterWord := nil;
  FChapterToc := nil;
  FChapterDoc := nil;
  FChapterTitle := nil;
  FTocIsChapters := False;
  EpubUnum1.Active := False;
  // EVERY PLATFORM since zip 600 (it was a touch build's): the book read
  // in a thread behind "Opening book", the window alive. The owner,
  // 2026-12-03 13:56: "The first launch of a book can take a while - need
  // a progress pop-up there as well" (the Mac's log: 4.1 s from "open:"
  // to its page with nothing to see, a streamed book). A desktop opens
  // the old way - at once, in the window's thread - only with
  // EPUBREADER_OPEN_DIRECT set (a way back should this misbehave there).
  if TouchBuild or (GetEnvironmentVariable('EPUBREADER_OPEN_DIRECT') = '') then
  begin
    // the background preparation (zip 390): a book it is preparing right
    // now is waited for - the job is part done, and two reads of one book
    // would both write its index; any other job stops at its next stage
    // and no new one starts until this open is over
    if (FPrep <> nil) and FPrep.OpenStarts(AFileName) then
    begin
      Inc(FOpenTicket);
      FOpening := True;
      FJoinName := AFileName;
      View1.Clear;
      HidePreview;
      ProgressStart(AFileName);
      FProgress.Step(2, 'Being prepared in the background - finishing that');
      if tmJoin = nil then
      begin
        tmJoin := TTimer.Create(Self);
        tmJoin.Interval := 250;
        tmJoin.OnTimer := tmJoinTimer;
      end;
      tmJoin.Enabled := True;
      DebugLog(Format('open: %s is being prepared in the background (%d %%) - waiting for that',
        [BookFileName(AFileName), FPrep.Progress]));
      Exit;
    end;
    // A phone (zip 327): the book is read in a thread - 4.5 s for a long
    // one, in which Android offers to close an app that does not answer -
    // and OpenDone makes it the open book. The window stays alive: the
    // library says "Opening ..." (CoverChosen), or the page is empty.
    Inc(FOpenTicket);
    FOpening := True;
    Ticket := FOpenTicket;
    Name := AFileName;
    View1.Clear;
    HidePreview;
    // THE STAGED OPEN (zip 332): a book with no index yet takes seconds
    // to read - its package is read first (milliseconds) and the page it
    // was left at shown from that alone; the rest follows behind it. With
    // an index the whole book is there in a moment, and no stage is
    // needed.
    Staged := not FileExists(BookIndexFile(AFileName));
    PDoc := -1;
    PWord := -1;
    K := RecentIndex(AFileName);
    if (K >= 0) and (FRecent[K].Doc >= 0) then
    begin
      PDoc := FRecent[K].Doc;
      PWord := FRecent[K].DocWord;
    end;
    UpdateControls;
    // "Opening book", 0 - 100 (owner, 2026-11-27 13:14: on the Shield the
    // screen stayed black or white for up to 15 s - Night Watch - and
    // looked dead). The thread says nothing until it is done: the count
    // creeps meanwhile, further for a book with no index yet (the long
    // read, the first time)
    ProgressStart(AFileName);
    FOpenChapters := Default(TChapterList);
    if Staged then
    begin
      // the read, then the chapters (counted, 55 - 72) in the thread
      FProgress.Step(2, 'Reading the book - the first time takes longest');
      FProgress.Creep(55, 6);
    end
    else
    begin
      FProgress.Step(2, 'Reading the book''s index');
      FProgress.Creep(45, 1);
    end;
    // where to read it: a book of the chosen folder is opened by Android
    // here, in the window's thread (Java), and read in the thread below
    try
      Path := BookOpenPath(AFileName);
    except
      on E: Exception do
      begin
        FOpening := False;
        ProgressFinish;
        DebugLog('open: ' + AFileName + ' - ' + E.Message);
        OpenFailedClear;
        BookOpenFailed(AFileName, E.Message);
        Exit;
      end;
    end;
    TThread.CreateAnonymousThread(
      procedure
      var
        Book: TEpubBook;
        Err: string;
        CF, CL: TArray<Integer>;
        C, F, L: Integer;
        Note: string;
        Header: TEpubBook;
        Chapters: TChapterList;
        Tick: UInt64;
        LastPct: Integer;
      begin
        Book := nil;
        Err := '';
        Note := '';
        Chapters := Default(TChapterList);
        if Staged then
          try
            Header := TEpubBook.CreateHeader(Path);
            TThread.Queue(nil,
              procedure
              begin
                PreviewReady(Header, PDoc, PWord, Ticket);
              end);
          except
            // no page first: the whole book says what is wrong with it
            Header := nil;
          end;
        try
          // with its words (the reader needs them at once) - from the
          // book's index when it has one (zip 330)
          Book := OpenBookIndexed(Name, Path, Note);
          // and each clip's words (zip 329: 0.1 s less in the window's
          // thread)
          SetLength(CF, Length(Book.Clips));
          SetLength(CL, Length(Book.Clips));
          for C := 0 to High(CF) do
            if Book.ClipWords(C, F, L) then
            begin
              CF[C] := F;
              CL[C] := L;
            end
            else
            begin
              CF[C] := -1;
              CL[C] := -1;
            end;
          // a book read in full has no chapters kept from last time: they
          // are made here too, not in the window's thread (zip 389: 6.2 s
          // of Night Watch's first open on the Shield froze the window),
          // the frame counting the marks
          // (zip 390: also a book whose index the background wrote but whose
          // chapters it had not made yet - it was stopped)
          if not Book.FromIndex or not BookPrepared(Name) then
          begin
            QueueOpenProgress(Ticket, 55, 'Finding the chapters');
            Tick := TThread.GetTickCount64;
            LastPct := 55;
            Chapters := MakeChapters(Book, CF,
              procedure(ADone, ATotal: Integer)
              var
                Pct: Integer;
              begin
                Pct := 55 + (17 * ADone) div Max(1, ATotal);
                if Pct <> LastPct then
                begin
                  LastPct := Pct;
                  QueueOpenProgress(Ticket, Pct, '');
                end;
              end);
            Note := Note + Format('; %d chapters made in the thread in %d ms', [Length(Chapters.Words),
              TThread.GetTickCount64 - Tick]);
          end;
        except
          on E: Exception do
          begin
            Err := E.Message;
            FreeAndNil(Book);
            Chapters := Default(TChapterList);
          end;
        end;
        TThread.Queue(nil,
          procedure
          begin
            if Note <> '' then
              DebugLog(Note);
            OpenDone(Name, Book, Err, Ticket, CF, CL, Chapters);
          end);
      end).Start;
    Exit;
  end;
  EpubUnum1.FileName := AFileName;
  EpubUnum1.Active := True;   // OnOpen or OnOpenFailed follows
  UpdateControls;
end;

procedure TfrmMain.PreviewReady(AHeader: TEpubBook; ADoc, AWord, ATicket: Integer);
var
  I: Integer;
begin
  // too late (the whole book is there) or for a book no longer wanted
  if (ATicket <> FOpenTicket) or not FOpening then
  begin
    AHeader.Free;
    Exit;
  end;
  if FPreviewView = nil then
  begin
    FPreviewEpub := TEpubUnum.Create(Self);
    FPreviewView := TEpubView.Create(Self);
    FPreviewView.Parent := View1;
    FPreviewView.Align := TAlignLayout.Client;
    FPreviewView.HitTest := False;
    FPreviewView.Epub := FPreviewEpub;
  end;
  // the page's look
  FPreviewView.FontFamily := View1.FontFamily;
  FPreviewView.FontSize := View1.FontSize;
  FPreviewView.LineHeight := View1.LineHeight;
  FPreviewView.Justify := View1.Justify;
  FPreviewView.ParagraphSpacing := View1.ParagraphSpacing;
  FPreviewView.PageMargin := View1.PageMargin;
  FPreviewView.ShowProgress := View1.ShowProgress;
  FPreviewView.TextColor := View1.TextColor;
  FPreviewView.BackgroundColor := View1.BackgroundColor;
  FPreviewView.LinkColor := View1.LinkColor;
  FPreviewView.NoteColor := View1.NoteColor;
  FPreviewEpub.Adopt(AHeader);   // the component frees it
  // no place kept: the first document of the reading order
  if (ADoc < 0) or (ADoc > High(AHeader.Documents)) then
  begin
    ADoc := 0;
    AWord := -1;
    for I := 0 to High(AHeader.Documents) do
      if AHeader.Documents[I].Linear then
      begin
        ADoc := I;
        Break;
      end;
  end;
  // the library (it says "Opening ...") makes way for the page
  HideLibrary;
  FPreviewView.Visible := True;
  FPreviewView.BringToFront;
  FPreviewView.ShowPreview(ADoc, AWord);
  // the frame over the page, the count going on
  if (FProgress <> nil) and FProgress.Active then
  begin
    FProgress.Step(8, 'Reading the book''s text - the first time takes longest');
    FProgress.Creep(55, 6);
  end;
  DebugLog(Format('open: a page shown from the package alone (document %d, word %d of it) - the book is ' +
    'still being read', [ADoc, AWord]));
end;

procedure TfrmMain.HidePreview;
begin
  if FPreviewView = nil then
    Exit;
  FPreviewView.Visible := False;
  FPreviewView.Clear;
  FPreviewEpub.Close;
end;

procedure TfrmMain.OpenDone(const AFileName: string; ABook: TEpubBook; const AError: string; ATicket: Integer;
  const AClipFirst, AClipLast: TArray<Integer>; const AChapters: TChapterList);
begin
  if ATicket <> FOpenTicket then
  begin
    // another book was asked for meanwhile: this one is not wanted
    DebugLog('open: ' + AFileName + ' read, but another book was asked for - dropped');
    ABook.Free;
    Exit;
  end;
  if ABook = nil then
  begin
    FOpening := False;
    ProgressFinish;
    HidePreview;
    // back to the library (its covers were faded for "Opening ...", or
    // the staged page had taken its place), and why
    OpenFailedClear;
    BookOpenFailed(AFileName, AError);
    Exit;
  end;
  DebugLog('open: read in its thread');
  if FProgress <> nil then
    FProgress.Step(72, 'Building the view');
  // the chapters the thread made, for OpenChapters
  FOpenChapters := AChapters;
  FClipFirst := AClipFirst;
  FClipLast := AClipLast;
  FClipsReady := True;
  // OnOpen follows - its steps one after the other from tmOpenStep
  // (OpenStep: the frame drawn between them); FOpening and the staged
  // page last until the page is laid out (OpenPage)
  try
    EpubUnum1.Adopt(ABook);
  except
    // the frame must not stay (it takes every key and tap)
    on E: Exception do
    begin
      OpenAbandoned(E.Message);
      raise;
    end;
  end;
  UpdateControls;
end;

procedure TfrmMain.btnOpenClick(Sender: TObject);
begin
  dlgOpen.Filter := 'EPUB books (*.epub)|*.epub|All files (*.*)|*.*';
  if dlgOpen.Execute then
    OpenBook(dlgOpen.FileName);
end;

procedure TfrmMain.EpubUnum1Open(Sender: TObject);
var
  B: TEpubBook;
  I, F, L: Integer;
  DocWords: TArray<Integer>;
  Ws: TEpubWordArray;
  K, Big: Integer;
  Why: string;
begin
  DebugLog('open: read, building the view');
  // its documents' layouts kept beside its index (index\<md5>.<n>.eul):
  // a chapter shown again is read back, not parsed and walked (zip 351) -
  // set before any document is shown
  EpubUnum1.Book.LayoutCache := ChangeFileExt(BookIndexFile(BookStableName(EpubUnum1.FileName)), '');
  // never the last space (zip 397): no layouts kept when there is none to
  // spare (64 MB: a long book's)
  if not StoreMayWrite(ExtractFilePath(EpubUnum1.Book.LayoutCache), 64 * 1024 * 1024, Why) then
  begin
    EpubUnum1.Book.LayoutCache := '';
    DebugLog('book: its page layouts not kept - ' + Why);
  end;
  DebugLog(Format('book: %d documents, %d words, %d clips', [Length(EpubUnum1.Book.Documents),
    EpubUnum1.Book.WordCount, Length(EpubUnum1.Book.Clips)]));
  // the biggest document (the one whose layout takes longest)
  if EpubUnum1.Book.WordCount > 0 then
  begin
    SetLength(DocWords, Length(EpubUnum1.Book.Documents));
    Ws := EpubUnum1.Book.Words;
    for K := 0 to High(Ws) do
      if (Ws[K].Document >= 0) and (Ws[K].Document <= High(DocWords)) then
        Inc(DocWords[Ws[K].Document]);
    Big := 0;
    for K := 1 to High(DocWords) do
      if DocWords[K] > DocWords[Big] then
        Big := K;
    if Length(DocWords) > 0 then
      DebugLog(Format('book: the biggest document is %d, %d words', [Big, DocWords[Big]]));
  end;
  B := EpubUnum1.Book;
  Caption := 'EpubReader - ' + B.Title;
  if FLearn then
    Caption := Caption + LEARN_TITLE;
  lbToc.BeginUpdate;
  try
    lbToc.Clear;
    for I := 0 to High(B.Toc) do
      lbToc.Items.Add(StringOfChar(' ', B.Toc[I].Level * 3) + B.Toc[I].Title);
  finally
    lbToc.EndUpdate;
  end;
  if FDark then
    ApplyTheme;   // the new items' text colour
  B.LoadText;
  // each clip's words - done already when the book was read in a thread
  // (OpenBook, zip 329)
  if not FClipsReady or (Length(FClipFirst) <> Length(B.Clips)) then
  begin
    SetLength(FClipFirst, Length(B.Clips));
    SetLength(FClipLast, Length(B.Clips));
    for I := 0 to High(B.Clips) do
      if B.ClipWords(I, F, L) then
      begin
        FClipFirst[I] := F;
        FClipLast[I] := L;
      end
      else
      begin
        FClipFirst[I] := -1;
        FClipLast[I] := -1;
      end;
  end;
  FClipsReady := False;
  DebugLog('open: the clips'' words known');
  // the rest in steps, the frame drawn between them (zip 388)
  OpenStep(76, 'Finding the chapters', OpenChapters);
end;

procedure TfrmMain.OpenChapters;
var
  I: Integer;
begin
  // The chapters: kept from the last opening when the book came from its
  // index (zip 333). Working them out lays out every document a chapter
  // mark falls in - 1.5 s of Night Watch's 2.4 s on the Pixel, in the
  // window's thread, and all of it the XML the index had saved reading.
  if LoadChapters then
    DebugLog(Format('open: %d chapters from last time', [Length(FChapterWord)]))
  else if FOpenChapters.Made then
  begin
    // made in OpenBook's thread (zip 389)
    ApplyChapters(FOpenChapters);
    SaveChapters;
    DebugLog(Format('open: %d chapters from its thread (%s)', [Length(FChapterWord), FChapterSource]));
  end
  else
  begin
    BuildChapters;
    SaveChapters;
    DebugLog('open: chapters built');
  end;
  FOpenChapters := Default(TChapterList);
  if FTocIsChapters then
  begin
    // the contents list holds no chapters that are read: the chapters
    // (audiobook marks, with the book's unread pages) are the list
    lbToc.BeginUpdate;
    try
      lbToc.Clear;
      for I := 0 to High(FChapterTitle) do
        lbToc.Items.Add(FChapterTitle[I]);
    finally
      lbToc.EndUpdate;
    end;
    if FDark then
      ApplyTheme;
  end;
  BuildNotesMenu;
  DebugLog('open: notes menu built');
  OpenStep(88, 'Laying out the page', OpenPage);
end;

procedure TfrmMain.OpenPage;
var
  B: TEpubBook;
  I, First, Back: Integer;
  Opened: string;
begin
  B := EpubUnum1.Book;
  // the first linear document with words
  First := 0;
  for I := 0 to High(B.Documents) do
    if B.Documents[I].Linear and (B.Documents[I].WordCount > 0) then
    begin
      First := I;
      Break;
    end;
  // A book read before goes back to where it was left - and its first
  // document was laid out here first, only to be dropped (zip 329; part
  // of 0.8 s on the Pixel). Now the first document is laid out only when
  // there is no place to go back to.
  // (the book's name: a book of a chosen folder was opened from the path
  // Android gave - BookStableName gives its address back)
  I := RecentIndex(BookStableName(EpubUnum1.FileName));
  Back := -1;
  if (I >= 0) and (FRecent[I].Word >= 0) and (FRecent[I].Word < B.WordCount) then
    Back := FRecent[I].Word;
  if Back < 0 then
  begin
    View1.ShowDocument(First);
    DebugLog('open: the first document laid out');
  end;
  // this book now: first in Recently Opened, and back where it was left
  FBookFile := BookStableName(EpubUnum1.FileName);
  if not IsBookAddress(FBookFile) then
    FBookFile := ExpandFileName(FBookFile);
  // its cover for the library (made once, cached)
  EnsureCover(FBookFile, B, B.Title);
  // each step logged: the Steam Deck crash comes after the cover (2026-11-17)
  DebugLog('open: cover done, hiding the library');
  HideLibrary;
  if Back >= 0 then
  begin
    DebugLog(Format('open: back to word %d (lays the page out)', [Back]));
    RestoreWord(Back);
  end;
  DebugLog('open: remembering the book');
  RememberBook;
  NoteOpened;
  View1.SetFocus;
  // the real page is laid out at the same place: the staged one goes
  // (OpenDone did this before zip 388), and the frame
  HidePreview;
  FOpening := False;
  ProgressFinish;
  UpdateControls;
  DebugLog('open: done (the page is drawn next)');
  // the store made to fit again: an index written for this book may have
  // taken it over its size (zip 397)
  TrimStore('a book opened');
  // it plays at once - queued, so the page is drawn first
  Opened := FBookFile;
  TThread.ForceQueue(nil,
    procedure
    begin
      AutoPlay(Opened);
    end);
end;

procedure TfrmMain.AutoPlay(const ABook: string);
const
  { A new book's start is looked for in this many clips from its first. }
  FRONT_CLIPS = 500;
  { A clip this much EARLIER in the audio than the clip before it, s:
    the narration's start (the clips before it were timed at its end). }
  FRONT_BACK_S = 60;
var
  B: TEpubBook;
  From: string;
  S: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (Length(B.Clips) = 0) or FLearn or FPlaying or FOpening or LibraryShowing or
    (FBookFile = '') or not SameText(FBookFile, ABook) then
    Exit;
  if FSeekClip >= 0 then
    From := Format('clip %d, where it was left', [FSeekClip])
  else if FClip >= 0 then
    From := Format('clip %d, where it was paused', [FClip])
  else
  begin
    // A new book: from where its NARRATION starts (zip 568). The first
    // clips of a built book can be timed at the audio's END - a title
    // page's words matched to the closing credits (the owner's Guards!
    // Guards!: clips 0 - 3 at 47871 s of 47877, so a new book began with
    // its last seconds and the page went to the last chapter). The last
    // place in the first FRONT_CLIPS where the audio goes BACK by more
    // than FRONT_BACK_S is the start; none: clip 0, as before.
    // (the rule is NarrationStartClip's since zip 607 - Home uses it too)
    S := NarrationStartClip;
    if S > 0 then
    begin
      FSeekClip := S;
      From := Format('from its start - clip %d at %.1f s; the %d clip(s) before it are timed at %.0f s, the ' +
        'audio''s end', [S, B.Clips[S].ClipBegin, S, B.Clips[0].ClipBegin]);
    end
    else
      From := 'from its start';
  end;
  DebugLog('open: playing at once (' + From + ')');
  btnPlayClick(nil);
end;

procedure TfrmMain.OpenStep(APercent: Single; const AStage: string; AProc: TProc);
begin
  if (FProgress = nil) or not FProgress.Active then
  begin
    AProc();
    Exit;
  end;
  FProgress.Step(APercent, AStage);
  FOpenNext := AProc;
  FOpenNextTicket := FOpenTicket;
  if tmOpenStep = nil then
  begin
    tmOpenStep := TTimer.Create(Self);
    tmOpenStep.Interval := 15;
    tmOpenStep.OnTimer := tmOpenStepTimer;
  end;
  tmOpenStep.Enabled := False;
  tmOpenStep.Enabled := True;
end;

procedure TfrmMain.tmOpenStepTimer(Sender: TObject);
var
  P: TProc;
begin
  tmOpenStep.Enabled := False;
  P := FOpenNext;
  FOpenNext := nil;
  if not Assigned(P) then
    Exit;
  // another book asked for meanwhile: this one's steps are not wanted
  if FOpenNextTicket <> FOpenTicket then
  begin
    DebugLog('open: another book was asked for - the rest of this one''s opening dropped');
    Exit;
  end;
  try
    P();
  except
    on E: Exception do
    begin
      OpenAbandoned(E.Message);
      raise;
    end;
  end;
end;

procedure TfrmMain.OpenAbandoned(const AWhy: string);
begin
  DebugLog('open: FAILED half-way - ' + AWhy);
  FOpenNext := nil;
  FOpening := False;
  HidePreview;
  ProgressFinish;
end;

procedure TfrmMain.ProgressStart(const AFileName: string);
var
  K: Integer;
  Title: string;
begin
  if FProgress = nil then
  begin
    FProgress := TProgressFrame.Create(Self);
    FProgress.Parent := Self;
  end;
  // already showing (the open waited for the background's job): its count
  // goes on from there
  if FProgress.Active then
    Exit;
  ProgressColours(FProgress);
  K := RecentIndex(AFileName);
  Title := '';
  if K >= 0 then
    Title := FRecent[K].Title;
  if Title = '' then
    Title := ChangeFileExt(BookFileName(AFileName), '');
  FProgress.Start('Opening book', Title);
end;

procedure TfrmMain.ProgressColours(AFrame: TProgressFrame);
begin
  if FDark then
    AFrame.SetColours($FF23262E, View1.TextColor, $FF34405A, $FF62A0EA)
  else
    AFrame.SetColours($FFFBFAF7, View1.TextColor, $FFD9E5F6, View1.LinkColor);
end;

function TfrmMain.ScanFrameShowing: Boolean;
begin
  Result := (FScanProgress <> nil) and FScanProgress.Active;
end;

procedure TfrmMain.ScanFrame;
var
  Busy, Want: Boolean;
  Total, Done: Integer;
  Name, Stage: string;
begin
  Busy := FScanReading or (Length(FScanQueue) > 0);
  // over the library only (owner 2026-11-28: "only required on Library
  // screen as if updated while reading the user won't even be aware");
  // not over a menu the user has open, nor over "Opening book"
  // (a desktop too since zip 599: a library's books are read this way)
  Want := Busy and LibraryShowing and not FOpening and
    not ((FProgress <> nil) and FProgress.Active) and not ((FPadMenu <> nil) and FPadMenu.Showing);
  if not Want then
  begin
    if ScanFrameShowing then
    begin
      FScanProgress.Finish;
      DebugLog('library: "Adding books" gone');
    end;
    Exit;
  end;
  if FScanProgress = nil then
  begin
    FScanProgress := TProgressFrame.Create(Self);
    FScanProgress.Parent := Self;
  end;
  if not FScanProgress.Active then
  begin
    ProgressColours(FScanProgress);
    // a library's books: said so (zip 599)
    if IsStreamName(FScanCurrent) or ((Length(FScanQueue) > 0) and IsStreamName(FScanQueue[0])) then
    begin
      Name := FScanCurrent;
      if Name = '' then
        Name := FScanQueue[0];
      // its own name, not "BookManager on ..." (zip 649, the owner: "we
      // don't really need the "BookManager on" text")
      FScanProgress.Start('Getting books from ' + ServerShortName(StreamFolderName(Name)),
        'Each book''s title and cover are fetched - they join the library when all are in');
    end
    else
      FScanProgress.Start('Adding books', 'New books found - they join the library when all are read');
    DebugLog(Format('library: "Adding books" shown (%d to read)', [Max(FScanTotal, 1)]));
  end;
  // read of those found (those already in the library count as read)
  Total := Max(FScanTotal, 1);
  Done := EnsureRange(FScanTotal - Length(FScanQueue) - Ord(FScanReading), 0, Total);
  if FScanReading then
  begin
    // (a file's name stands for the title until the book is read)
    Name := StringReplace(ChangeFileExt(BookFileName(FScanCurrent), ''), '_', ' ', [rfReplaceAll]);
    if IsStreamName(FScanCurrent) then
      Stage := Format('Book %d of %d - fetching "%s"', [Min(Done + 1, Total), Total, Name])
    else
      Stage := Format('Reading "%s" - book %d of %d', [Name, Min(Done + 1, Total), Total]);
  end
  else
    Stage := Format('%d of %d read', [Done, Total]);
  FScanProgress.Step(Done * 100 / Total, Stage);
  // on towards the next book meanwhile
  if FScanReading then
    FScanProgress.Creep((Done + 1) * 100 / Total, 1.5);
end;

procedure TfrmMain.QueueOpenProgress(ATicket: Integer; APercent: Single; const AStage: string);
begin
  TThread.Queue(nil,
    procedure
    begin
      if (ATicket = FOpenTicket) and (FProgress <> nil) and FProgress.Active then
      begin
        FProgress.Step(APercent, AStage);
        // on towards the next step's start meanwhile
        FProgress.Creep(APercent + 1, 2);
      end;
    end);
end;

procedure TfrmMain.ProgressFinish;
begin
  if FProgress <> nil then
    FProgress.Finish;
  // the open is over: the background goes on, after its quiet time, with
  // the books after this one first
  if FPrep <> nil then
  begin
    FPrep.Hold(PREP_QUIET_MS);
    FPrep.Resume;
    PrepList;
  end;
end;

procedure TfrmMain.StartPrep;
begin
  FPrep := TBookPrep.Create(PrepareBook, PrepDone);
  FPrep.Hold(PREP_QUIET_MS);
  PrepList;
end;

function TfrmMain.PrepNames: TArray<string>;
var
  Order: TArray<Integer>;
  I, K, Start: Integer;
  Name: string;

  { Adds AName unless it is the open book, is in already or is prepared. }
  procedure Add(const AName: string);
  var
    J: Integer;
  begin
    if (AName = '') or SameBook(AName, FBookFile) then
      Exit;
    // a streamed book while its BookManager is away: when it is back
    // (zip 392)
    if IsStreamName(AName) and not StreamReachable(AName) then
      Exit;
    for J := 0 to High(Result) do
      if SameBook(Result[J], AName) then
        Exit;
    if not BookPrepared(AName) then
      Result := Result + [AName];
  end;

begin
  Result := nil;
  Order := LibraryOrder;
  // the cover selected in the library first (it may be opened next)
  if LibraryShowing and (FCoverSel >= 0) and (FCoverSel <= High(FCoverImages)) then
  begin
    K := FCoverImages[FCoverSel].Tag;
    if (K >= 0) and (K <= High(FRecent)) then
      Add(FRecent[K].FileName);
  end;
  // the books after the open one (the next of a series), then round
  Start := 0;
  if FBookFile <> '' then
    for I := 0 to High(Order) do
      if SameBook(FRecent[Order[I]].FileName, FBookFile) then
      begin
        Start := I + 1;
        Break;
      end;
  for I := 0 to High(Order) do
  begin
    Name := FRecent[Order[(Start + I) mod Length(Order)]].FileName;
    Add(Name);
  end;
end;

procedure TfrmMain.PrepList;
var
  Names: TArray<string>;
  Was: string;
begin
  if FPrep = nil then
    Exit;
  Names := PrepNames;
  // the store full (zip 397): no more books prepared - an open still
  // makes way for its own
  if StoreFull and (Length(Names) > 0) then
  begin
    if not FStoreFullSaid then
      DebugLog(Format('prep: the book storage is full (%s of %s) - %d book(s) not prepared until there is room',
        [StoreText(FStoreUsed), StoreText(FStoreBudget), Length(Names)]));
    FStoreFullSaid := True;
    Names := nil;
  end
  else if not StoreFull then
    FStoreFullSaid := False;
  FPrep.SetList(Names);
  // logged when it changes (the first and how many)
  if Length(Names) = 0 then
    Was := '(none)'
  else
    Was := Format('%d, first %s', [Length(Names), BookFileName(Names[0])]);
  if Was <> FPrepListWas then
  begin
    FPrepListWas := Was;
    DebugLog('prep: books to prepare in the background: ' + Was);
  end;
end;

procedure TfrmMain.PrepDone(const AName: string; AOutcome: TBookPrepOutcome; const AMessage: string; AMs: UInt64);
begin
  case AOutcome of
    bpoDone:
      begin
        DebugLog(Format('prep: %s ready (%.1f s)', [BookFileName(AName), AMs / 1000]));
        // the store grows by it (zip 397): full, the preparation stops
        if FStoreUsed >= 0 then
        begin
          Inc(FStoreUsed, FileBytes(BookIndexFile(AName)) + FileBytes(BookChaptersFile(AName)));
          if StoreFull then
            PrepList;
        end;
        // read, but its index not kept - no room on the volume: the store
        // looked at again (its budget shrinks to what the volume spares,
        // and the preparation stops), not this book again and again
        if not BookPrepared(AName) then
          TrimStore('an index not kept');
      end;
    bpoStopped:
      DebugLog(Format('prep: %s stopped after %.1f s (a book was opened) - again later', [BookFileName(AName),
        AMs / 1000]));
    bpoFailed:
      DebugLog(Format('prep: %s FAILED after %.1f s - %s', [BookFileName(AName), AMs / 1000, AMessage]));
  end;
  // an open waiting for this job goes on - the fast way when it is done,
  // the usual way when not
  if (FJoinName <> '') and SameBook(AName, FJoinName) then
  begin
    FJoinName := '';
    if tmJoin <> nil then
      tmJoin.Enabled := False;
    FOpening := False;
    DebugLog('open: the background''s job is over - opening ' + BookFileName(AName));
    OpenBook(AName);
  end;
end;

{ --- the store: what is kept of each book, held to a size (zip 397) }

function TfrmMain.StoreBudgetMB: Integer;
begin
  if FStoreMB > 0 then
    Result := FStoreMB
  else if FTV then
    Result := STORE_TV_MB
  else if TouchBuild then
    Result := STORE_PHONE_MB
  else
    Result := STORE_DESKTOP_MB;
end;

function TfrmMain.StoreFull: Boolean;
begin
  Result := (FStoreBudget > 0) and (FStoreUsed >= FStoreBudget);
end;

procedure TfrmMain.NoteOpened;
var
  I: Integer;
begin
  I := RecentIndex(FBookFile);
  if I < 0 then
    Exit;
  Inc(FRecent[I].Opens);
  FRecent[I].LastOpen := Now;
end;

procedure TfrmMain.StepStore(ADelta: Integer);
var
  I, J, Cur: Integer;
begin
  Cur := StoreBudgetMB;
  // the size now among the menu's (the first not smaller)
  J := High(STORE_SIZES_MB);
  for I := High(STORE_SIZES_MB) downto 0 do
    if STORE_SIZES_MB[I] >= Cur then
      J := I;
  J := (J + ADelta + Length(STORE_SIZES_MB)) mod Length(STORE_SIZES_MB);
  FStoreMB := STORE_SIZES_MB[J];
  SaveSettings;
  DebugLog(Format('store: its size set to %d MB', [FStoreMB]));
  if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_MAIN) then
    SetMainValue(MENU_STORE)
  // Book indexes on the Storage page (zip 669)
  else if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_STORAGE) then
    ShowStoragePage(STORE_ROW_INDEXES);
  TrimStore('its size set');
end;

procedure TfrmMain.TrimStore(const AWhy: string);
var
  UseList: TArray<TStoreUse>;
  U: TStoreUse;
  I, K, Best: Integer;
  Current, IndexFolder, CoverFolder, Why: string;
  Chosen: Int64;
begin
  // one at a time: asked again meanwhile - once more after
  if FStoreBusy then
  begin
    if FStoreAgain = '' then
      FStoreAgain := AWhy;
    Exit;
  end;
  FStoreBusy := True;
  Why := AWhy;
  Current := '';
  if FPrep <> nil then
    Current := FPrep.Current;
  SetLength(UseList, Length(FRecent));
  for I := 0 to High(FRecent) do
  begin
    U.Key := LowerCase(ChangeFileExt(ExtractFileName(BookIndexFile(FRecent[I].FileName)), ''));
    U.Opens := FRecent[I].Opens;
    U.LastOpen := FRecent[I].LastOpen;
    U.Rank := I;
    // the open book, the one being prepared, one an open waits for
    U.Keep := ((FBookFile <> '') and SameBook(FRecent[I].FileName, FBookFile)) or
      ((Current <> '') and SameBook(FRecent[I].FileName, Current)) or
      ((FJoinName <> '') and SameBook(FRecent[I].FileName, FJoinName));
    UseList[I] := U;
  end;
  // and the STORE_KEEP_OPENED opened last (by when, else the library's
  // order)
  for K := 1 to STORE_KEEP_OPENED do
  begin
    Best := -1;
    for I := 0 to High(UseList) do
      if (UseList[I].Opens > 0) and not UseList[I].Keep and ((Best < 0) or
        (UseList[I].LastOpen > UseList[Best].LastOpen) or
        ((UseList[I].LastOpen = UseList[Best].LastOpen) and (UseList[I].Rank < UseList[Best].Rank))) then
        Best := I;
    if Best >= 0 then
      UseList[Best].Keep := True;
  end;
  IndexFolder := ExtractFilePath(BookIndexFile('x.epub'));
  CoverFolder := ExtractFilePath(CoverFile('x.epub'));
  Chosen := Int64(StoreBudgetMB) * 1024 * 1024;
  TThread.CreateAnonymousThread(
    procedure
    var
      Scan: TStoreScan;
      VolFree, Budget, After, Freed: Int64;
      Gone: TArray<string>;
      Key: string;
    begin
      Scan := Default(TStoreScan);
      After := 0;
      Freed := 0;
      Gone := nil;
      VolFree := -1;
      Budget := Chosen;
      try
        Scan := StoreScan(IndexFolder, CoverFolder);
        VolFree := StoreFree(IndexFolder);
        // never the last space: the budget is what the volume can spare
        // when that is less - and below what is kept now when the volume
        // has less than STORE_RESERVE free (other apps filled it): books
        // make way until it has
        if VolFree >= 0 then
          Budget := Min(Budget, Max(Int64(0), Scan.Total + VolFree - STORE_RESERVE));
        Gone := StoreVictims(Scan, UseList, Budget, After);
        for Key in Gone do
          Inc(Freed, StoreDropBook(IndexFolder, Key));
      except
        on E: Exception do
          DebugLog('store: not looked through - ' + E.Message);
      end;
      TThread.Queue(nil,
        procedure
        begin
          StoreDone(Scan, Gone, Freed, Budget, VolFree, Why);
        end);
    end).Start;
end;

procedure TfrmMain.StoreDone(const AScan: TStoreScan; const AGone: TArray<string>; AFreed, ABudget, AFree: Int64;
  const AWhy: string);
var
  Names, Key, Again: string;
  I, J: Integer;
  Found: Boolean;
begin
  FStoreBusy := False;
  FStoreUsed := AScan.Total - AFreed;
  FStoreBudget := ABudget;
  if AWhy = 'start' then
    DebugLog(Format('store: %s for %d book(s) - indexes %s, chapters %s, page layouts %s, unfinished %s; ' +
      'covers %s (%d, not counted); %s free on the volume, %s always kept free', [StoreText(AScan.Total),
      Length(AScan.Books), StoreText(AScan.Indexes), StoreText(AScan.Chapters), StoreText(AScan.Layouts),
      StoreText(AScan.Temps), StoreText(AScan.Covers), AScan.CoverCount, StoreText(AFree),
      StoreText(STORE_RESERVE)]));
  if ABudget < Int64(StoreBudgetMB) * 1024 * 1024 then
    DebugLog(Format('store: the volume has room for %s only (its size is %d MB) - %s free, %s kept free',
      [StoreText(ABudget), StoreBudgetMB, StoreText(AFree), StoreText(STORE_RESERVE)]));
  if Length(AGone) > 0 then
  begin
    Names := '';
    for J := 0 to High(AGone) do
    begin
      Found := False;
      for I := 0 to High(FRecent) do
      begin
        Key := LowerCase(ChangeFileExt(ExtractFileName(BookIndexFile(FRecent[I].FileName)), ''));
        if Key = AGone[J] then
        begin
          Names := Names + ', ' + ChangeFileExt(BookFileName(FRecent[I].FileName), '');
          if FRecent[I].Opens = 0 then
            Names := Names + ' (never opened)';
          Found := True;
          Break;
        end;
      end;
      if not Found then
        Names := Names + ', ' + AGone[J] + ' (not in the library)';
    end;
    DebugLog(Format('store: %s (%s) - %d book(s) made way, %s freed, %s now of %s: %s', [AWhy,
      StoreText(AScan.Total), Length(AGone), StoreText(AFreed), StoreText(FStoreUsed), StoreText(ABudget),
      Copy(Names, 3, MaxInt)]));
    // room made: the books that failed for want of it may be tried again
    if FPrep <> nil then
      FPrep.Forgive('');
  end
  else if AWhy <> 'start' then
    DebugLog(Format('store: %s - %s of %s', [AWhy, StoreText(FStoreUsed), StoreText(ABudget)]));
  if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_MAIN) then
    SetMainValue(MENU_STORE)
  // what Book indexes says, on the Storage page (zip 669)
  else if (FPadMenu <> nil) and FPadMenu.Showing and (FMenuMode = MODE_STORAGE) then
    ShowStoragePage(STORE_ROW_INDEXES);
  if FStoreAgain <> '' then
  begin
    Again := FStoreAgain;
    FStoreAgain := '';
    TrimStore(Again);
    Exit;
  end;
  // the preparation goes on, or stops, by the room there is
  PrepList;
end;

procedure TfrmMain.tmJoinTimer(Sender: TObject);
begin
  if (FJoinName = '') or (FPrep = nil) or (FProgress = nil) or not FProgress.Active then
  begin
    tmJoin.Enabled := False;
    Exit;
  end;
  // the job's count, to 90: the open's own steps after it are short
  if SameBook(FPrep.Current, FJoinName) then
    FProgress.Step(Max(2, FPrep.Progress * 0.9), '');
end;

procedure TfrmMain.EpubUnum1OpenFailed(Sender: TObject; const AMessage: string);
begin
  DebugLog('open failed: ' + AMessage);
  OpenFailedClear;
  OpenFailedSay('', AMessage);
end;

procedure TfrmMain.lbTocChange(Sender: TObject);
var
  B: TEpubBook;
  I, K: Integer;
begin
  if FSyncingToc then
    Exit;
  B := EpubUnum1.Book;
  I := lbToc.ItemIndex;
  if FTocIsChapters then
  begin
    if (B <> nil) and (I >= 0) and (I <= High(FChapterWord)) then
      GoChapter(I);
    Exit;
  end;
  if (B = nil) or (I < 0) or (I > High(B.Toc)) or (B.Toc[I].Document < 0) then
    Exit;
  // the chapter of this entry (entries at one place share a chapter)
  for K := 0 to High(FChapterToc) do
    if FChapterToc[K] = I then
    begin
      GoChapter(K);
      Exit;
    end;
  View1.ShowFragment(B.Toc[I].Document, B.Toc[I].Fragment);
  UpdateControls;
end;

function TfrmMain.LoadChapters: Boolean;
var
  B: TEpubBook;
  L: TChapterList;
begin
  Result := False;
  B := EpubUnum1.Book;
  if (B = nil) or not B.FromIndex then
    Exit;
  // the file read and checked against the book (uChapters, zip 416)
  if not LoadChaptersFile(BookStableName(EpubUnum1.FileName), B, L) then
    Exit;
  ApplyChapters(L);
  Result := True;
end;

procedure TfrmMain.SaveChapters;
var
  B: TEpubBook;
  L: TChapterList;
begin
  B := EpubUnum1.Book;
  if (B = nil) or not FileExists(BookIndexFile(BookStableName(EpubUnum1.FileName))) then
    Exit;
  L.Words := FChapterWord;
  L.Tocs := FChapterToc;
  L.Docs := FChapterDoc;
  L.Titles := FChapterTitle;
  L.TocIsChapters := FTocIsChapters;
  L.Source := FChapterSource;
  L.Breaks := View1.ChapterBreaks;
  L.Made := True;
  try
    SaveChaptersFile(BookChaptersFile(BookStableName(EpubUnum1.FileName)), B, L);
  except
    on Ex: Exception do
      DebugLog('chapters: not kept - ' + Ex.Message);
  end;
end;

procedure TfrmMain.BuildChapters;
begin
  DebugLog('chapters: building');
  ApplyChapters(MakeChapters(EpubUnum1.Book, FClipFirst, nil));
end;

procedure TfrmMain.ApplyChapters(const AList: TChapterList);
begin
  FChapterWord := AList.Words;
  FChapterToc := AList.Tocs;
  FChapterDoc := AList.Docs;
  FChapterTitle := AList.Titles;
  FTocIsChapters := AList.TocIsChapters;
  FChapterSource := AList.Source;
  View1.ChapterBreaks := AList.Breaks;
end;

function TfrmMain.ChapterOfWord(AWord: Integer): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FChapterWord) do
    if FChapterWord[I] <= AWord then
      Result := I
    else
      Break;
end;

function TfrmMain.CurrentWord: Integer;
var
  B: TEpubBook;
begin
  Result := -1;
  B := EpubUnum1.Book;
  if B = nil then
    Exit;
  if (FClip >= 0) and (FClip <= High(FClipFirst)) and (FClipFirst[FClip] >= 0) and
    (B.Clips[FClip].Document = View1.Document) then
    Result := FClipFirst[FClip]
  else if (View1.Document >= 0) and (View1.Document <= High(B.Documents)) then
    Result := B.Documents[View1.Document].FirstWord;
end;

function TfrmMain.ClipFromWord(AWord: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FClipFirst) do
    if FClipFirst[I] >= AWord then
      Exit(I);
  Result := -1;
end;

procedure TfrmMain.GoClip(AClip: Integer);
var
  B: TEpubBook;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (AClip < 0) or (AClip > High(B.Clips)) then
    Exit;
  if FPlaying then
  begin
    StartClip(AClip);
    Exit;
  end;
  // paused or stopped: show it; Play starts here
  FClip := AClip;
  FSeekClip := AClip;
  DebugLog(Format('go to clip %d (document %d): laying out', [AClip, B.Clips[AClip].Document]));
  if B.Clips[AClip].Document <> View1.Document then
    View1.ShowDocument(B.Clips[AClip].Document);
  if FClipFirst[AClip] >= 0 then
  begin
    ShowReadHighlight(FClipFirst[AClip], FClipLast[AClip]);
    // the layout itself happens here (ScrollToWord lays the document out)
    View1.ScrollToWord(FClipFirst[AClip], True);
    SyncToc(FClipFirst[AClip]);
  end;
  DebugLog(Format('go to clip %d: shown (%d blocks, %d laid out)', [AClip, LayoutBlocks, View1.LaidOutBlocks]));
  UpdateControls;
end;

procedure TfrmMain.GoChapter(AChapter: Integer);
var
  B: TEpubBook;
  C, Limit: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (AChapter < 0) or (AChapter > High(FChapterWord)) then
    Exit;
  // Learn to read: the next step starts in the new chapter
  FLearnFirst := -1;
  if FChapterToc[AChapter] >= 0 then
    View1.ShowFragment(FChapterDoc[AChapter], B.Toc[FChapterToc[AChapter]].Fragment)
  else
  begin
    // an audiobook mark can be inside the document shown
    if FChapterDoc[AChapter] <> View1.Document then
      View1.ShowDocument(FChapterDoc[AChapter]);
    View1.ScrollToWord(FChapterWord[AChapter]);
  end;
  SyncToc(FChapterWord[AChapter]);
  // the audio follows: the chapter's first clip - one inside the chapter
  // (a chapter without audio does not jump to a later chapter's)
  C := ClipFromWord(FChapterWord[AChapter]);
  if AChapter < High(FChapterWord) then
    Limit := FChapterWord[AChapter + 1]
  else
    Limit := MaxInt;
  if (C >= 0) and (FClipFirst[C] < Limit) then
    GoClip(C)
  else
  begin
    // nothing to hear here: stop, and Play starts with the shown chapter
    StopPlaying;
    FClip := -1;
    FSeekClip := -1;
    View1.ClearHighlight;
    UpdateControls;
  end;
end;

procedure TfrmMain.SyncToc(AWord: Integer);
var
  K: Integer;
begin
  K := ChapterOfWord(AWord);
  if FTocIsChapters then
  begin
    if (K < 0) or (lbToc.ItemIndex = K) then
      Exit;
  end
  else
  begin
    if (K < 0) or (FChapterToc[K] < 0) or (lbToc.ItemIndex = FChapterToc[K]) then
      Exit;
    K := FChapterToc[K];
  end;
  FSyncingToc := True;
  try
    lbToc.ItemIndex := K;
  finally
    FSyncingToc := False;
  end;
end;

function TfrmMain.WordBlock(AWord: Integer): Integer;
var
  B: TEpubBook;
  D: Integer;
begin
  B := EpubUnum1.Book;
  D := B.Words[AWord].Document;
  if (FUnitLayout = nil) or (FUnitDoc <> D) then
  begin
    FreeAndNil(FUnitLayout);
    FUnitLayout := B.DocumentLayout(D);
    FUnitDoc := D;
  end;
  Result := B.BlockOfWord(FUnitLayout, D, AWord);
end;

function TfrmMain.IsUnitStart(AWord: Integer): Boolean;
begin
  Result := IsUnitStartOf(AWord, StepUnit);
end;

function TfrmMain.IsUnitStartOf(AWord, AUnit: Integer): Boolean;
var
  B: TEpubBook;
begin
  B := EpubUnum1.Book;
  if AWord <= 0 then
    Exit(True);
  if B.Words[AWord - 1].Document <> B.Words[AWord].Document then
    Exit(True);
  if (AUnit <> UNIT_PARAGRAPH) and EpubEndsSentence(B.Words[AWord - 1].Text) then
    Exit(True);
  if (AUnit = UNIT_PHRASE) and EndsPhrase(B.Words[AWord - 1].Text) then
    Exit(True);
  Result := WordBlock(AWord - 1) <> WordBlock(AWord);
end;

function TfrmMain.UnitStart(AWord: Integer): Integer;
begin
  Result := UnitStartOf(AWord, StepUnit);
end;

function TfrmMain.UnitEnd(AWord: Integer): Integer;
begin
  Result := UnitEndOf(AWord, StepUnit);
end;

function TfrmMain.UnitStartOf(AWord, AUnit: Integer): Integer;
begin
  Result := AWord;
  while not IsUnitStartOf(Result, AUnit) do
    Dec(Result);
end;

function TfrmMain.UnitEndOf(AWord, AUnit: Integer): Integer;
var
  B: TEpubBook;
begin
  B := EpubUnum1.Book;
  Result := AWord;
  while (Result + 1 < B.WordCount) and not IsUnitStartOf(Result + 1, AUnit) do
    Inc(Result);
end;

function TfrmMain.StepUnit: Integer;
begin
  if cbStep.ItemIndex < 0 then
    Result := UNIT_SENTENCE
  else if FLearn then
    Result := cbStep.ItemIndex
  else
    Result := cbStep.ItemIndex + UNIT_SENTENCE;
end;

procedure TfrmMain.FillSteps;
var
  Was: Integer;
  Handler: TNotifyEvent;
begin
  if cbStep.Count > 0 then
    Was := StepUnit
  else
    Was := UNIT_SENTENCE;
  Handler := cbStep.OnChange;
  cbStep.OnChange := nil;
  try
    cbStep.Items.Clear;
    if FLearn then
    begin
      cbStep.Items.Add('Phrase');
      Was := UNIT_PHRASE;   // the mode starts with phrases
    end
    else if Was < UNIT_SENTENCE then
      Was := UNIT_SENTENCE;
    cbStep.Items.Add('Sentence');
    cbStep.Items.Add('Paragraph');
    if FLearn then
      cbStep.ItemIndex := Was
    else
      cbStep.ItemIndex := Was - UNIT_SENTENCE;
  finally
    cbStep.OnChange := Handler;
  end;
  cbStepChange(nil);
end;

procedure TfrmMain.cbStepChange(Sender: TObject);
var
  Name: string;
begin
  case StepUnit of
    UNIT_PHRASE: Name := 'phrase';
    UNIT_PARAGRAPH: Name := 'paragraph';
  else
    Name := 'sentence';
  end;
  if FLearn then
  begin
    btnPrevClip.Hint := 'Previous ' + Name + ' - said, then stops';
    btnNextClip.Hint := 'Next ' + Name + ' - said, then stops';
  end
  else
  begin
    btnPrevClip.Hint := 'Previous ' + Name;
    btnNextClip.Hint := 'Next ' + Name;
  end;
  // the unit shown is redone in the new size at the next step
end;

procedure TfrmMain.btnLearnClick(Sender: TObject);
begin
  FLearn := not FLearn;
  btnLearn.IsPressed := FLearn;
  miLearn.IsChecked := FLearn;
  RefreshMenu;
  FLearnFirst := -1;
  FLearnLast := -1;
  if FLearn then
    StopPlaying;
  // obvious at a glance: green band and highlight, title, status, hints
  Caption := StringReplace(Caption, LEARN_TITLE, '', []);
  if FLearn then
  begin
    Caption := Caption + LEARN_TITLE;
    btnPlay.Hint := 'Say the highlighted words again (R)';
  end
  else
    btnPlay.Hint := 'Play / pause (P)';
  ApplyTheme;
  FillSteps;
  UpdateControls;
end;

function TfrmMain.OpenClipAudio(AClip: Integer): Boolean;
var
  B: TEpubBook;
  C: TEpubClip;
  Target: string;
  I, First: Integer;
  Offset, Size: Int64;
  InBook: Boolean;
  Url, Kept, KeptFrom: string;
  Src, Dst: TFileStream;
begin
  DebugLog(Format('clip %d: opening its audio', [AClip]));
  Result := False;
  B := EpubUnum1.Book;
  if (B = nil) or (FPlayer = nil) or (AClip < 0) or (AClip > High(B.Clips)) then
    Exit;
  C := B.Clips[AClip];
  try
    if C.AudioPath <> FAudioPath then
    begin
      // A player that plays a part of a file (Android's) plays the audio
      // where it lies in the book: no copy. Zip 321 - copying a 900 MB
      // m4b took the phone nine seconds in the window's thread, and
      // Android offered to close the app ("isn't responding").
      InBook := False;
      KeptFrom := '';
      if AudioInBook(B.Zip, C.AudioPath, Offset, Size) then
        try
          // a book streamed from BookManager (zip 392): its audio streamed
          // too, the player asking BookManager for it (its /slice)
          if IsStreamName(B.Zip.FileName) then
          begin
            // the device's own copy of it first (zip 443): played where it
            // lies in the copy
            Kept := StreamCachedCopy(B.Zip.FileName);
            InBook := (Kept <> '') and FPlayer.OpenPart(Kept, Offset, Size);
            if InBook then
              DebugLog(Format('clip %d: playing %s from this device''s copy of the book (%d bytes at %d)',
                [AClip, C.AudioPath, Size, Offset]))
            else if Kept <> '' then
            begin
              // a player of whole files (a desktop's FFmpeg) with the copy
              // here (zip 565): the audio is copied out of the COPY below,
              // as a book of this computer's is - not asked of BookManager.
              // Until 565 it went to BookManager's /slice though "kept here
              // - read from this copy from now on" had been logged
              KeptFrom := Kept;
              DebugLog(Format('clip %d: %s is in this device''s copy of the book (%d bytes at %d) - copied out ' +
                'for the player', [AClip, C.AudioPath, Size, Offset]));
            end
            else
            begin
              // a copy kept here while it plays, when there is room
              StreamCacheBook(B.Zip.FileName);
              Url := StreamAudioUrl(B.Zip.FileName, Offset, Size);
              // a web library's book: the reader's own /slice (zip 472) -
              // none when its list has not come or no port was free
              if (Url = '') and IsWebName(B.Zip.FileName) then
                raise Exception.Create(StreamFolderName(B.Zip.FileName) + ' has not answered, or no port was ' +
                  'free for its audio here');
              if Url = '' then
                raise Exception.Create('its BookManager is not on the network now');
              InBook := FPlayer.OpenUrl(Url);
              if InBook then
                DebugLog(Format('clip %d: streaming %s from %s (%d bytes at %d)', [AClip, C.AudioPath,
                  StreamFolderName(B.Zip.FileName), Size, Offset]));
            end;
          end
          else
            InBook := FPlayer.OpenPart(B.Zip.FileName, Offset, Size);
          if InBook and not IsStreamName(B.Zip.FileName) then
            DebugLog(Format('clip %d: playing %s inside the book (%d bytes at %d), no copy', [AClip, C.AudioPath,
              Size, Offset]));
        except
          on E: Exception do
          begin
            // a streamed book: no copy - its audio may be 900 MB, over the
            // network in the window's thread (zip 392); said instead
            if IsStreamName(B.Zip.FileName) then
              raise Exception.Create('the audio could not be streamed from ' + StreamFolderName(B.Zip.FileName) +
                ' - ' + E.Message);
            // the copy is tried instead
            InBook := False;
            DebugLog(Format('clip %d: not played inside the book - %s', [AClip, E.Message]));
          end;
        end;
      if not InBook then
      begin
        // FFmpeg streams a file: the book's audio is extracted once
        // The file name is made HERE, never from the path inside the book:
        // that path is the book's to choose, and one with backslashes and
        // '..', or an absolute one (which System.IOUtils.TPath.Combine returns as it is),
        // wrote the book's bytes anywhere on the disk. It is
        // <book number>-<first clip of this audio file><extension>, so a
        // second book never finds the first one's file under its own name.
        First := AClip;
        for I := 0 to AClip do
          if B.Clips[I].AudioPath = C.AudioPath then
          begin
            First := I;
            Break;
          end;
        Target := System.IOUtils.TPath.Combine(FAudioFolder, Format('%d-%d%s', [EpubUnum1.BookSerial, First,
          SafeAudioExtension(C.AudioPath)]));
        if not TFile.Exists(Target) then
        begin
          ForceDirectories(FAudioFolder);
          if KeptFrom <> '' then
          begin
            // out of the copy kept of a streamed book: its bytes as they
            // lie there (stored - AudioInBook), no network
            DebugLog(Format('clip %d: copying %s out of %s to %s', [AClip, C.AudioPath, KeptFrom, Target]));
            try
              Src := TFileStream.Create(KeptFrom, fmOpenRead or fmShareDenyNone);
              try
                Dst := TFileStream.Create(Target, fmCreate);
                try
                  Src.Position := Offset;
                  Dst.CopyFrom(Src, Size);
                finally
                  Dst.Free;
                end;
              finally
                Src.Free;
              end;
            except
              on E: Exception do
              begin
                // no half file left to be taken for the audio next time
                System.SysUtils.DeleteFile(Target);
                // the copy gone since it was looked at (zip 669: deleted by
                // hand on the Deck - "a System Exception"): the audio from
                // its server, as if there were no copy
                Url := StreamAudioUrl(B.Zip.FileName, Offset, Size);
                if (Url = '') or not FPlayer.OpenUrl(Url) then
                  raise Exception.Create('this device''s copy of the book could not be read (' + E.Message +
                    '), and its audio could not be streamed from ' + StreamFolderName(B.Zip.FileName));
                DebugLog(Format('clip %d: the copy could not be read (%s) - streaming %s from %s', [AClip,
                  E.Message, C.AudioPath, StreamFolderName(B.Zip.FileName)]));
                FAudioPath := C.AudioPath;
                Exit(True);
              end;
            end;
          end
          else
          begin
            DebugLog(Format('clip %d: extracting %s to %s', [AClip, C.AudioPath, Target]));
            B.Zip.Extract(C.AudioPath, Target);
          end;
          DebugLog(Format('clip %d: extracted, %d bytes', [AClip, TFile.GetSize(Target)]));
        end;
        DebugLog(Format('clip %d: opening it in the player', [AClip]));
        FPlayer.Open(Target);
        DebugLog(Format('clip %d: open', [AClip]));
      end;
      FAudioPath := C.AudioPath;
    end;
    Result := True;
  except
    on E: Exception do
    begin
      DebugLog(Format('clip %d: %s', [AClip, E.Message]));
      FSoundNote := E.Message;
      UpdateControls;
    end;
  end;
end;

procedure TfrmMain.SayWords(AFirst, ALast: Integer);
var
  B: TEpubBook;
  W, CFirst, CLast, C: Integer;
  T0, T1: Double;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (AFirst < 0) or (ALast < AFirst) then
    Exit;
  StopPlaying;
  FLearnFirst := AFirst;
  FLearnLast := ALast;
  if B.Words[AFirst].Document <> View1.Document then
    View1.ShowDocument(B.Words[AFirst].Document);
  View1.HighlightUnit(-1, -1);
  View1.Highlight(AFirst, ALast);
  View1.ScrollToWord(AFirst, True);
  SyncToc(AFirst);
  // the clips of the unit's first and last words that have one
  CFirst := -1;
  for W := AFirst to ALast do
  begin
    CFirst := ClipOfWord(W);
    if CFirst >= 0 then
      Break;
  end;
  CLast := -1;
  if CFirst >= 0 then
    for W := ALast downto AFirst do
    begin
      C := ClipOfWord(W);
      // one audio file: a unit across two parts is said up to the first's end
      if (C >= 0) and SameText(B.Clips[C].AudioPath, B.Clips[CFirst].AudioPath) and
        (B.Clips[C].ClipEnd > B.Clips[CFirst].ClipBegin) then
      begin
        CLast := C;
        Break;
      end;
    end;
  if CLast < 0 then
  begin
    // nothing to hear (not read in this recording): shown only, and the
    // unit said before is cut off
    if FPlayer <> nil then
      FPlayer.Pause;
    UpdateControls;
    Exit;
  end;
  // Play after this goes on from the unit
  FClip := CFirst;
  FSeekClip := CFirst;
  if not OpenClipAudio(CFirst) then
    Exit;
  T0 := Max(0, B.Clips[CFirst].ClipBegin - SAY_PAD_BEFORE);
  T1 := B.Clips[CLast].ClipEnd + SAY_PAD_AFTER;
  try
    FPlayer.PlayRange(T0, T1);
  except
    on E: Exception do
      FSoundNote := E.Message;
  end;
  UpdateControls;
end;

procedure TfrmMain.LearnStep(ADirection: Integer);
var
  B: TEpubBook;
  W: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (B.WordCount = 0) then
    Exit;
  if FLearnFirst < 0 then
  begin
    // no unit said yet: from the word being read (paused) - Next goes
    // on to the unit after it, Previous says its own; nothing read yet:
    // the page's first unit
    W := CurrentWord;
    if W < 0 then
      Exit;
    W := UnitStart(W);
    if (ADirection > 0) and (FClip >= 0) then
    begin
      W := UnitEnd(W) + 1;
      if W >= B.WordCount then
        Exit;
    end;
  end
  else if ADirection > 0 then
  begin
    // the unit after the one shown (redone in the step chosen now)
    W := UnitEnd(UnitStart(FLearnLast)) + 1;
    if W >= B.WordCount then
      Exit;
  end
  else
  begin
    W := UnitStart(FLearnFirst);
    if W = 0 then
      Exit;
    W := UnitStart(W - 1);
  end;
  if (W < 0) or (W >= B.WordCount) then
    Exit;
  SayWords(W, UnitEnd(W));
end;

procedure TfrmMain.btnDarkClick(Sender: TObject);
begin
  FDark := not FDark;
  miDark.IsChecked := FDark;
  RefreshMenu;
  ApplyTheme;
end;

procedure TfrmMain.ApplyTheme;
var
  I: Integer;
begin
  // the page
  if FDark then
  begin
    View1.BackgroundColor := DARK_PAGE;
    View1.TextColor := DARK_TEXT;
    if FLearn then
      View1.HighlightColor := LEARN_HIGHLIGHT_DARK
    else
      View1.HighlightColor := DARK_HIGHLIGHT;
    View1.LinkColor := DARK_LINK;
    View1.NoteColor := DARK_NOTE;
    View1.UnitHighlightColor := DARK_UNIT_HIGHLIGHT;
  end
  else
  begin
    // TEpubView's own defaults: warm paper
    View1.BackgroundColor := $FFFBF7EF;
    View1.TextColor := $FF222222;
    if FLearn then
      View1.HighlightColor := LEARN_HIGHLIGHT
    else
      View1.HighlightColor := $FFFFE08A;
    View1.LinkColor := $FF1A5FB4;
    View1.NoteColor := $FFEDE6D6;
    View1.UnitHighlightColor := UNIT_HIGHLIGHT;
  end;
  // the library has the page's colours
  if recLibrary <> nil then
  begin
    recLibrary.Fill.Color := View1.BackgroundColor;
    lblLibrary.TextSettings.FontColor := View1.TextColor;
  end;
  // the library's top - its title, its hint, the time - with the page's
  // words too: they took their colour only when the library was drawn,
  // so Dark turned on in the menu left them dark grey on the dark page
  // (the owner, Steam Deck, 2026-12-05 00:13; zip 655)
  if lblLibTitle <> nil then
    lblLibTitle.TextSettings.FontColor := View1.TextColor;
  if lblLibHint <> nil then
    lblLibHint.TextSettings.FontColor := View1.TextColor;
  if lblLibClock <> nil then
    lblLibClock.TextSettings.FontColor := View1.TextColor;
  // Learn to read: the green band behind the tool bar
  recLearn.Visible := FLearn;
  if FDark then
    recLearn.Fill.Color := LEARN_BAR_DARK
  else
    recLearn.Fill.Color := LEARN_BAR;
  // the window behind the tool bar
  if FDark then
  begin
    Fill.Kind := TBrushKind.Solid;
    Fill.Color := DARK_PANEL;
  end
  else if TouchBuild then
  begin
    // behind the system's bars and the touch bar: the page's colour
    Fill.Kind := TBrushKind.Solid;
    Fill.Color := View1.BackgroundColor;
  end
  else
    Fill.Kind := TBrushKind.None;
  // the status line
  if FDark then
  begin
    lblStatus.StyledSettings := lblStatus.StyledSettings - [TStyledSetting.FontColor];
    lblStatus.TextSettings.FontColor := DARK_PANEL_TEXT;
  end
  else
    lblStatus.StyledSettings := lblStatus.StyledSettings + [TStyledSetting.FontColor];
  if (lblLibBarTitle <> nil) and FDark then
  begin
    lblLibBarTitle.StyledSettings := lblLibBarTitle.StyledSettings - [TStyledSetting.FontColor];
    lblLibBarTitle.TextSettings.FontColor := DARK_PANEL_TEXT;
  end
  else if lblLibBarTitle <> nil then
    lblLibBarTitle.StyledSettings := lblLibBarTitle.StyledSettings + [TStyledSetting.FontColor];
  if FDark then
  begin
    lblSpeed.StyledSettings := lblSpeed.StyledSettings - [TStyledSetting.FontColor];
    lblSpeed.TextSettings.FontColor := DARK_PANEL_TEXT;
  end
  else
    lblSpeed.StyledSettings := lblSpeed.StyledSettings + [TStyledSetting.FontColor];
  // the contents: the items' text here, the background in TocApplyStyle
  for I := 0 to lbToc.Count - 1 do
    if FDark then
    begin
      lbToc.ListItems[I].StyledSettings := lbToc.ListItems[I].StyledSettings - [TStyledSetting.FontColor];
      lbToc.ListItems[I].TextSettings.FontColor := DARK_PANEL_TEXT;
    end
    else
      lbToc.ListItems[I].StyledSettings := lbToc.ListItems[I].StyledSettings + [TStyledSetting.FontColor];
  // Dark: FMX's transparent list box style, so the form's dark Fill shows
  // through - the plain style's white background (not reliably reachable
  // by name) left light text on white: unreadable (owner, zip 10).
  if FDark then
    lbToc.StyleLookup := 'transparentlistboxstyle'
  else
    lbToc.StyleLookup := '';
  lbToc.NeedStyleLookup;
  lbToc.ApplyStyleLookup;
  // the tool bar's buttons keep the platform style (their icons follow it)
end;

procedure TfrmMain.TocApplyStyle(Sender: TObject);
var
  O: TFmxObject;
begin
  // a fresh copy of the style: light as the style made it; dark: its
  // background made dark too, should the style still have one (a style
  // without 'transparentlistboxstyle' falls back to the plain one)
  if not FDark then
    Exit;
  O := lbToc.FindStyleResource('background');
  if O is TShape then
  begin
    TShape(O).Fill.Kind := TBrushKind.Solid;
    TShape(O).Fill.Color := DARK_PANEL;
  end
  else if O is TControl then
    TControl(O).Opacity := 0;   // a background of another kind: hidden
end;

procedure TfrmMain.btnPrevClick(Sender: TObject);
var
  K, W: Integer;
begin
  // the start of this chapter; at its start already, the one before
  W := CurrentWord;
  K := ChapterOfWord(W);
  if (K >= 0) and (FClip >= 0) and (W > FChapterWord[K]) and
    (ClipFromWord(FChapterWord[K]) <> FClip) then
    GoChapter(K)
  else if K > 0 then
    GoChapter(K - 1)
  else if K = 0 then
    GoChapter(0);
end;

procedure TfrmMain.btnNextClick(Sender: TObject);
var
  K: Integer;
begin
  K := ChapterOfWord(CurrentWord);
  if K < High(FChapterWord) then
    GoChapter(K + 1);
end;

procedure TfrmMain.btnSmallerClick(Sender: TObject);
begin
  // not below Steam's least on a Steam Deck
  if SteamOnDeck and (View1.FontSize - SIZE_STEP < SIZE_MIN_DECK) then
    Exit;
  if View1.FontSize > 10 then
    View1.FontSize := View1.FontSize - SIZE_STEP;
end;

procedure TfrmMain.btnLargerClick(Sender: TObject);
begin
  if View1.FontSize < 60 then
    View1.FontSize := View1.FontSize + SIZE_STEP;
end;

function TfrmMain.FirstClipOfDocument(ADoc: Integer): Integer;
var
  B: TEpubBook;
  I: Integer;
begin
  Result := -1;
  B := EpubUnum1.Book;
  if B = nil then
    Exit;
  for I := 0 to High(B.Clips) do
    if B.Clips[I].Document = ADoc then
      Exit(I);
end;

function TfrmMain.ClipOfWord(AWord: Integer): Integer;
var
  I: Integer;
begin
  for I := 0 to High(FClipFirst) do
    if (AWord >= FClipFirst[I]) and (AWord <= FClipLast[I]) then
      Exit(I);
  Result := -1;
end;

procedure TfrmMain.StartClip(AClip: Integer);
var
  B: TEpubBook;
  C: TEpubClip;
begin
  DebugLog(Format('clip %d: starting', [AClip]));
  B := EpubUnum1.Book;
  if (B = nil) or (AClip < 0) or (AClip > High(B.Clips)) then
    Exit;
  C := B.Clips[AClip];
  FSeekClip := -1;
  if FPlayer = nil then
  begin
    // no sound: show the clip at least
    FClip := AClip;
    if C.Document <> View1.Document then
      View1.ShowDocument(C.Document);
    if FClipFirst[AClip] >= 0 then
    begin
      ShowReadHighlight(FClipFirst[AClip], FClipLast[AClip]);
      View1.ScrollToWord(FClipFirst[AClip], True);
    end;
    UpdateControls;
    Exit;
  end;
  if not OpenClipAudio(AClip) then
    Exit;
  // Play reads on: Learn to read's unit is left
  FLearnFirst := -1;
  try
    DebugLog(Format('clip %d: play from %.3f s', [AClip, C.ClipBegin]));
    FPlayer.Play(C.ClipBegin);
    DebugLog(Format('clip %d: playing', [AClip]));
  except
    on E: Exception do
    begin
      DebugLog(Format('clip %d: %s', [AClip, E.Message]));
      FSoundNote := E.Message;
      UpdateControls;
      Exit;
    end;
  end;
  FPlaying := True;
  FClip := -2;   // the timer highlights the clip it finds
  tmPlay.Enabled := True;
  UpdateControls;
end;

procedure TfrmMain.StopPlaying;
begin
  DebugLog('stop playing');
  tmPlay.Enabled := False;
  if FPlaying and (FPlayer <> nil) then
    FPlayer.Pause;
  FPlaying := False;
  UpdateControls;
end;

procedure TfrmMain.btnPlayClick(Sender: TObject);
var
  B: TEpubBook;
  C: Integer;
begin
  DebugLog('play / pause clicked');
  B := EpubUnum1.Book;
  if (B = nil) or (Length(B.Clips) = 0) or LibraryShowing then
    Exit;
  if FLearn then
  begin
    // Learn to read: Play says what is highlighted again (a hard word:
    // click it, then Play as often as needed) - it never reads on
    StopPlaying;
    if FLearnFirst >= 0 then
      SayWords(FLearnFirst, FLearnLast)
    else if CurrentWord >= 0 then
      SayWords(UnitStart(CurrentWord), UnitEnd(UnitStart(CurrentWord)));
    Exit;
  end;
  if FPlaying then
  begin
    StopPlaying;
    Exit;
  end;
  if FSeekClip >= 0 then
  begin
    // a jump while paused: play from there
    C := FSeekClip;
    StartClip(C);
    Exit;
  end;
  if (FPlayer <> nil) and (FClip >= 0) and (B.Clips[FClip].Document = View1.Document) and
    (FPlayer.FileName <> '') and not FPlayer.Ended then
  begin
    // resume where it was paused
    FPlayer.Resume;
    FPlaying := True;
    tmPlay.Enabled := True;
    UpdateControls;
    Exit;
  end;
  C := FirstClipOfDocument(View1.Document);
  if C < 0 then
    C := 0;
  StartClip(C);
end;

procedure TfrmMain.btnPrevClipClick(Sender: TObject);
var
  B: TEpubBook;
  W, S, C: Integer;
  AtStart: Boolean;
begin
  if FLearn then
  begin
    LearnStep(-1);
    Exit;
  end;
  B := EpubUnum1.Book;
  W := CurrentWord;
  if (B = nil) or (W < 0) or (Length(B.Clips) = 0) then
    Exit;
  S := UnitStart(W);
  C := ClipFromWord(S);
  // at (or just past) the start of this sentence: the one before
  if FPlaying and (C >= 0) and (FPlayer <> nil) and SameText(B.Clips[C].AudioPath, FAudioPath) then
    AtStart := FPlayer.Position - B.Clips[C].ClipBegin < BACK_GRACE
  else
    AtStart := (C < 0) or (FClip <= C);
  if AtStart and (S > 0) then
  begin
    S := UnitStart(S - 1);
    C := ClipFromWord(S);
  end;
  if C >= 0 then
    GoClip(C);
end;

procedure TfrmMain.btnNextClipClick(Sender: TObject);
var
  B: TEpubBook;
  W, C: Integer;
begin
  if FLearn then
  begin
    LearnStep(1);
    Exit;
  end;
  B := EpubUnum1.Book;
  W := CurrentWord;
  if (B = nil) or (W < 0) or (Length(B.Clips) = 0) then
    Exit;
  repeat
    Inc(W);
  until (W >= B.WordCount) or IsUnitStart(W);
  if W >= B.WordCount then
    Exit;
  C := ClipFromWord(W);
  // always forward, even when a clip holds several sentences
  if (C >= 0) and (C <= FClip) then
    C := FClip + 1;
  if (C >= 0) and (C <= High(B.Clips)) then
    GoClip(C);
end;

procedure TfrmMain.View1WordClick(Sender: TObject; AWord: Integer);
var
  C: Integer;
begin
  PointerUsed;
  // Bedtime (zip 705): a tap is only a possible bookmark
  if BedtimeOnPage then
  begin
    BedMark('a tap');
    Exit;
  end;
  if FLearn then
  begin
    // the phrase / sentence / paragraph (cbStep) the word is in - a click
    // that said one word left Play repeating just that word (owner)
    SayWords(UnitStart(AWord), UnitEnd(UnitStart(AWord)));
    Exit;
  end;
  // READING: a click on a word does nothing since zip 607 (it had read
  // from that word - the owner: "In book Left click sets the current
  // word and jumps there (bad)"; a stray click lost the place). Learn to
  // read's click, above, is that mode's way of saying a word and is left.
  C := ClipOfWord(AWord);
  DebugLog(Format('mouse: a click on word %d (clip %d) - not acted on', [AWord, C]));
end;

function TfrmMain.BedtimeOnPage: Boolean;
begin
  Result := FBedtime and (EpubUnum1.Book <> nil) and not LibraryShowing and not FPadMenu.Showing and
    not ((FCoverPick <> nil) and FCoverPick.Showing);
end;

procedure TfrmMain.BedMark(const AWhat: string);
var
  Lines: TStringList;
  C, Gap: Integer;
begin
  if not FBedtime or (EpubUnum1.Book = nil) then
    Exit;
  // two minutes at least between two (the owner: "Any pressed before in
  // this 2 minute window are simply thrown away")
  if FBedLastAt > 0 then
  begin
    Gap := Round((Now - FBedLastAt) * SecsPerDay);
    if Gap < BED_MARK_GAP_S then
    begin
      DebugLog(Format('bedtime: %s - %d s after the last bookmark, not kept', [AWhat, Gap]));
      Exit;
    end;
  end;
  C := FClip;
  if C < 0 then
    C := FSeekClip;
  if C < 0 then
  begin
    DebugLog(Format('bedtime: %s - no clip lit, no bookmark', [AWhat]));
    Exit;
  end;
  Lines := TStringList.Create;
  try
    // another book's bookmarks: begun again
    if FBedBook <> FBookFile then
    begin
      FBedBook := FBookFile;
      FBedMarks := '';
    end;
    Lines.Text := FBedMarks;
    Lines.Add(FormatDateTime('yyyy"-"mm"-"dd hh":"nn":"ss', Now) + '=' + IntToStr(C));
    while Lines.Count > BED_MARKS_KEPT do
      Lines.Delete(0);
    FBedMarks := Lines.Text;
  finally
    Lines.Free;
  end;
  FBedLastAt := Now;
  SaveSettings;
  DebugLog(Format('bedtime: %s - a bookmark at clip %d', [AWhat, C]));
end;

procedure TfrmMain.SetReadMode(AMode: Integer);
begin
  case AMode of
    // Normal
    0:
      begin
        FBedtime := False;
        if FLearn then
          btnLearnClick(nil);
      end;
    // Learning = Learn to read
    1:
      begin
        FBedtime := False;
        if not FLearn then
          btnLearnClick(nil);
      end;
    // Bedtime: its bookmarks begun again (Recall's too - the owner: "reset
    // the next time Bedtime mode is selected"); the book plays on
    2:
      begin
        if FLearn then
          btnLearnClick(nil);
        FBedtime := True;
        FBedBook := FBookFile;
        FBedMarks := '';
        FBedLastAt := 0;
        SaveSettings;
      end;
  else
    Exit;
  end;
  DebugLog('reading mode: ' + READ_MODE_NAMES[AMode]);
end;

procedure TfrmMain.ShowReadModes;
var
  Items: TArray<TPadMenuItem>;
  I, Cur, N: Integer;
  Lines: TStringList;
  S: string;
begin
  if FBedtime then
    Cur := 2
  else if FLearn then
    Cur := 1
  else
    Cur := 0;
  N := 0;
  if (FBedBook <> '') and (FBedBook = FBookFile) then
  begin
    Lines := TStringList.Create;
    try
      Lines.Text := FBedMarks;
      N := Lines.Count;
    finally
      Lines.Free;
    end;
  end;
  FMenuMode := MODE_READ_MODES;
  SetLength(Items, 4);
  for I := 0 to 2 do
  begin
    S := READ_MODE_NAMES[I];
    if I = Cur then
      S := S + '  (now)';
    Items[I] := TPadMenu.Item(S);
  end;
  if N > 0 then
    Items[3] := TPadMenu.Item(Format('%s - %d bookmark(s)', [READ_MODE_NAMES[3], N]))
  else
    Items[3] := TPadMenu.Item(READ_MODE_NAMES[3] + ' - no bookmarks in this book');
  PadMenuColors;
  FPadMenu.Show('Reading mode', Items, Cur, PadMenuFoot(False));
  RefreshPadFoot;
end;

procedure TfrmMain.ShowRecall;
var
  Items: TArray<TPadMenuItem>;
  Lines: TStringList;
  I, K, C, First, Last, Chap: Integer;
  T, Txt: string;
  B: TEpubBook;
begin
  B := EpubUnum1.Book;
  Items := nil;
  FRecallClips := nil;
  if (B <> nil) and (FBedBook <> '') and (FBedBook = FBookFile) then
  begin
    Lines := TStringList.Create;
    try
      Lines.Text := FBedMarks;
      // the newest first
      for I := Lines.Count - 1 downto 0 do
      begin
        C := StrToIntDef(Lines.ValueFromIndex[I], -1);
        if (C < 0) or (C > High(B.Clips)) then
          Continue;
        T := Lines.Names[I];
        // the time; the day too when it is not today
        if Copy(T, 1, 10) = FormatDateTime('yyyy"-"mm"-"dd', Now) then
          Txt := Copy(T, 12, 8)
        else
          Txt := T;
        // its chapter, by the clip's first word
        Chap := -1;
        if B.ClipWords(C, First, Last) then
          for K := 0 to High(FChapterWord) do
            if FChapterWord[K] <= First then
              Chap := K;
        if (Chap >= 0) and (Chap < lbToc.Count) then
          Txt := Txt + ' - ' + Trim(lbToc.Items[Chap]);
        Items := Items + [TPadMenu.Item(Txt)];
        FRecallClips := FRecallClips + [C];
      end;
    finally
      Lines.Free;
    end;
  end;
  if Length(Items) = 0 then
    Items := [TPadMenu.Item('No bookmarks in this book (Bedtime keeps them)')];
  FMenuMode := MODE_RECALL;
  PadMenuColors;
  FPadMenu.Show('Recall', Items, 0, PadMenuFoot(False));
  RefreshPadFoot;
end;

procedure TfrmMain.View1Edge(Sender: TObject; AForward: Boolean);
var
  B: TEpubBook;
  D, Step: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or LibraryShowing or (View1.Document < 0) then
    Exit;
  // the next (or previous) document of the reading order - a foreword,
  // a part's title page, a chapter: all of the book can be read by
  // scrolling, without the sound (owner, 2026-11-26: the page stopped at
  // the end of a foreword until its last words were played)
  if AForward then
    Step := 1
  else
    Step := -1;
  D := View1.Document;
  repeat
    Inc(D, Step);
  until (D < 0) or (D > High(B.Documents)) or B.Documents[D].Linear;
  if (D < 0) or (D > High(B.Documents)) then
    Exit;
  if AForward then
    DebugLog(Format('scrolled on: document %d, from its start', [D]))
  else
    DebugLog(Format('scrolled back: document %d, from its end', [D]));
  // paused: Play starts with what is shown now, not with a jump made
  // before (playing, the sound goes on and the page follows it again)
  if not FPlaying then
    FSeekClip := -1;
  View1.ShowDocument(D, not AForward);
  if B.Documents[D].WordCount > 0 then
    SyncToc(B.Documents[D].FirstWord);
end;

procedure TfrmMain.View1DocumentChange(Sender: TObject);
var
  B: TEpubBook;
  T: TEpubLayoutTimes;
begin
  // where the time of the document's layout went (zip 338): the view's
  // own laying out comes after this line, up to "shown"
  B := EpubUnum1.Book;
  if B <> nil then
  begin
    T := B.LastLayoutTimes;
    if T.Cached then
      DebugLog(Format('document %d: its layout read back from the cache in %d ms (%d blocks)', [T.Doc, T.ReadMs,
        LayoutBlocks]))
    else
      DebugLog(Format('document %d: its layout made in %d ms - unzipped %d, parsed %d, style sheets %d, blocks ' +
        '%d (%d blocks); kept in %d ms', [T.Doc, T.ReadMs + T.ParseMs + T.StyleMs + T.WalkMs, T.ReadMs, T.ParseMs,
        T.StyleMs, T.WalkMs, LayoutBlocks, T.SaveMs]));
  end;
  UpdateControls;
end;

procedure TfrmMain.tmPlayTimer(Sender: TObject);
var
  B: TEpubBook;
  T: Double;
  C, I: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (FPlayer = nil) or not FPlaying then
    Exit;
  // the time of the sound really being heard
  T := FPlayer.Position;
  C := B.ClipAt(FAudioPath, T);
  if (C <> FClip) and (C >= 0) then
  begin
    // the first clips of a play, and every change of document, in the
    // debug log (a document laid out can take long - Linux)
    if (FClip < 0) or (B.Clips[C].Document <> View1.Document) then
      DebugLog(Format('clip %d at %.3f s (document %d)', [C, T, B.Clips[C].Document]));
    FClip := C;
    if B.Clips[C].Document <> View1.Document then
    begin
      DebugLog(Format('document %d: laying out', [B.Clips[C].Document]));
      View1.ShowDocument(B.Clips[C].Document);
    end;
    if FClipFirst[C] >= 0 then
    begin
      ShowReadHighlight(FClipFirst[C], FClipLast[C]);
      View1.ScrollToWord(FClipFirst[C], True);
      SyncToc(FClipFirst[C]);
    end;
    if FClip = C then
      DebugLog(Format('clip %d: shown (%d blocks, %d laid out)', [C, LayoutBlocks, View1.LaidOutBlocks]));
    UpdateControls;
  end;
  if FPlayer.LastError <> '' then
  begin
    FSoundNote := FPlayer.LastError;
    StopPlaying;
    Exit;
  end;
  // this audio file has played out: go on with the next file's first clip
  if FPlayer.Ended then
  begin
    I := Max(FClip, 0);
    while (I <= High(B.Clips)) and (B.Clips[I].AudioPath = FAudioPath) do
      Inc(I);
    if I <= High(B.Clips) then
      StartClip(I)
    else
      StopPlaying;
  end;
end;

procedure TfrmMain.UpdateControls;
var
  B: TEpubBook;
  S: string;
begin
  // View > Differences...: a book with places to list
  if miDifferences <> nil then
    miDifferences.Enabled := (EpubUnum1.Book <> nil) and (Length(EpubUnum1.Book.Differences) > 0);
  if FPlaying <> FAwake then
  begin
    // read aloud with nobody at the controls: SteamOS (Game Mode) goes by
    // input only and would dim, then sleep
    FAwake := FPlaying;
    if FPlaying then
      InhibitStart(ikDisplay, 'Reading aloud')
    else
      InhibitStop(ikDisplay);
    DebugLog('screen: ' + InhibitText);
  end;
  // a phone, tablet or TV: uInhibit does nothing there
  UpdateScreenOn;
  // the lock screen (iOS; zip 439)
  UpdateNowPlaying;
  B := EpubUnum1.Book;
  btnPrev.Enabled := (B <> nil) and (Length(FChapterWord) > 0) and not LibraryShowing;
  btnNext.Enabled := (B <> nil) and (ChapterOfWord(CurrentWord) < High(FChapterWord)) and not LibraryShowing;
  // nothing plays while the library shows
  btnPlay.Enabled := (B <> nil) and (Length(B.Clips) > 0) and not LibraryShowing;
  btnPrevClip.Enabled := btnPlay.Enabled;
  btnNextClip.Enabled := btnPlay.Enabled;
  if FPlaying then
    SetIcon(btnPlay, ICON_PAUSE)
  else
    SetIcon(btnPlay, ICON_PLAY);
  // the touch bar's three follow the tool bar's
  if btnTouchPlay <> nil then
  begin
    btnTouchPlay.Enabled := btnPlay.Enabled;
    btnTouchPrevClip.Enabled := btnPlay.Enabled;
    btnTouchNextClip.Enabled := btnPlay.Enabled;
    if FPlaying then
      SetIcon(btnTouchPlay, ICON_PAUSE)
    else
      SetIcon(btnTouchPlay, ICON_PLAY);
  end;
  // the library: no bar at the foot (its player and page buttons do
  // nothing there) - the Menu button is in the title (owner 2026-11-28
  // 11:48: "There is no point showing the player controls ... the only
  // thing needed is the menu button"; zip 419)
  if layTouch <> nil then
  begin
    layTouch.Visible := not LibraryShowing;
    if btnLibMenu <> nil then
      btnLibMenu.Visible := LibraryShowing;
  end;
  // a desktop's window (zip 562, owner 05:41: "The top toolbar has no
  // useful functions for the library screen"): the library's own bar
  // while the library shows, the reading bar with a page
  if (layLibBar <> nil) and not MenuLayout then
  begin
    if layLibBar.Visible <> LibraryShowing then
    begin
      layLibBar.Position.Y := layTop.Position.Y;
      layLibBar.Visible := LibraryShowing;
      layTop.Visible := not LibraryShowing;
    end;
  end;
  if LibraryShowing and TouchBuild then
    S := 'Library - tap a cover to read'
  else if LibraryShowing then
    S := 'Library - click a cover to read'
  else if B = nil then
    S := 'No book open'
  else
  begin
    S := Format('%s - document %d of %d', [B.Title, View1.Document + 1, Length(B.Documents)]);
    if Length(B.Clips) = 0 then
      S := S + ' - no audio (no media overlays)'
    else if FPlaying then
      S := S + Format(' - playing %s', [ExtractFileName(StringReplace(FAudioPath, '/', PathDelim, [rfReplaceAll]))]);
  end;
  if FSoundNote <> '' then
    S := S + ' - ' + FSoundNote;
  if FOpenWithNote <> '' then
    S := S + ' - ' + FOpenWithNote;
  // "debug": true in the settings - where the chapters came from
  if FDebug and (B <> nil) and (FChapterSource <> '') then
    S := S + ' - chapters: ' + FChapterSource;
  if FLearn then
    S := 'LEARN TO READ - ' + S;
  lblStatus.Text := S;
end;

procedure TfrmMain.RemotePressed(AKey: Word);
var
  Pic, Button, Words: string;
begin
  // the Remote page left some way that did not say so: ended
  if FRemoteHelp and not (FPadMenu.Showing and (FMenuMode = MODE_CONTROLS)) then
    RemoteHelpEnd;
  // turned off, or the Remote page shows (its picture follows its rows)
  if not FRemotePresses or FRemoteHelp then
    Exit;
  case AKey of
    vkUp:
      begin
        Pic := 'up';
        Button := 'Up';
      end;
    vkDown:
      begin
        Pic := 'down';
        Button := 'Down';
      end;
    vkLeft:
      begin
        Pic := 'left';
        Button := 'Left';
      end;
    vkRight:
      begin
        Pic := 'right';
        Button := 'Right';
      end;
    vkReturn:
      begin
        Pic := 'ok';
        Button := 'OK';
      end;
    vkMediaPlayPause, vkPlay:
      begin
        Pic := 'playpause';
        Button := 'Play / Pause';
      end;
    vkHardwareBack:
      begin
        Pic := 'back';
        Button := 'Back';
      end;
    vkApps, vkMenu:
      begin
        Pic := 'menu';
        Button := 'Menu';
      end;
  else
    Exit;
  end;
  // what it did: TvKey's words (Back is not TvKey's)
  Words := Button;
  if (AKey <> vkHardwareBack) and (FTvWhat <> '') then
  begin
    if FTvWhat.StartsWith(Button, True) then
      Words := FTvWhat
    else
      Words := Button + ': ' + FTvWhat;
  end;
  ShowRemotePress(Pic, Words);
end;

procedure TfrmMain.ShowRemotePress(const AName, ACaption: string);
const
  EDGE = 24;
  PAD = 12;
var
  FileName: string;
  Tick: UInt64;
  H, W, FontSize: Single;
begin
  if FRemoteBox = nil then
  begin
    FRemoteBox := TRectangle.Create(Self);
    FRemoteBox.Parent := Self;
    FRemoteBox.HitTest := False;
    FRemoteBox.Stroke.Kind := TBrushKind.None;
    FRemoteBox.Fill.Kind := TBrushKind.Solid;
    FRemoteBox.Fill.Color := $E0101828;
    FRemoteBox.XRadius := PAD;
    FRemoteBox.YRadius := PAD;
    FRemoteBox.Padding.Rect := RectF(PAD, PAD, PAD, PAD);
    FRemoteBox.Visible := False;
    FRemoteText := TLabel.Create(Self);
    FRemoteText.Parent := FRemoteBox;
    FRemoteText.Align := TAlignLayout.Bottom;
    FRemoteText.HitTest := False;
    FRemoteText.StyledSettings := FRemoteText.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
    FRemoteText.TextSettings.FontColor := TAlphaColors.White;
    FRemoteText.TextSettings.HorzAlign := TTextAlign.Center;
    FRemoteText.TextSettings.VertAlign := TTextAlign.Leading;
    FRemoteText.TextSettings.WordWrap := True;
    FRemoteImage := TImage.Create(Self);
    FRemoteImage.Parent := FRemoteBox;
    FRemoteImage.Align := TAlignLayout.Client;
    FRemoteImage.HitTest := False;
    FRemoteImage.WrapMode := TImageWrapMode.Fit;
    FRemoteTimer := TTimer.Create(Self);
    FRemoteTimer.Enabled := False;
    FRemoteTimer.Interval := REMOTE_PRESS_MS;
    FRemoteTimer.OnTimer := RemoteTimerTimer;
  end;
  if AName <> FRemoteShown then
  begin
    FileName := System.IOUtils.TPath.Combine(System.IOUtils.TPath.Combine(System.IOUtils.TPath.GetDocumentsPath,
      REMOTE_FOLDER), REMOTE_MODEL + '-' + AName + '.png');
    if not FileExists(FileName) then
    begin
      // not rendered before the build (tools/render_remote.py), or not
      // deployed: no picture - said once
      if not FRemoteLogged then
        DebugLog('remote: no picture ' + FileName + ' - rendered (art/remotes/README.md) and deployed?');
      FRemoteLogged := True;
      Exit;
    end;
    Tick := TThread.GetTickCount64;
    FRemoteImage.Bitmap.LoadFromFile(FileName);
    FRemoteShown := AName;
    if not FRemoteLogged then
      DebugLog(Format('remote: the press pictures from %s (the first, %s: %d x %d, %d ms)', [ExtractFilePath(FileName),
        AName, FRemoteImage.Bitmap.Width, FRemoteImage.Bitmap.Height, TThread.GetTickCount64 - Tick]));
    FRemoteLogged := True;
  end;
  // the bottom right corner, under half the window's height: the picture
  // (about 0.42 as wide as high), its words under it
  FontSize := ClientHeight / 40;
  if FontSize < 14 then
    FontSize := 14;
  FRemoteText.TextSettings.Font.Size := FontSize;
  FRemoteText.Height := FontSize * 3.4;
  H := ClientHeight * 0.45;
  W := (H - FRemoteText.Height - 2 * PAD) * 0.42 + 2 * PAD;
  if W < FontSize * 12 then
    W := FontSize * 12;
  FRemoteBox.SetBounds(ClientWidth - W - EDGE, ClientHeight - H - EDGE, W, H);
  FRemoteText.Text := ACaption;
  FRemoteText.Visible := True;
  FRemoteBox.Visible := True;
  FRemoteBox.BringToFront;
  FRemoteTimer.Enabled := False;
  FRemoteTimer.Enabled := True;
end;

procedure TfrmMain.RemoteTimerTimer(Sender: TObject);
begin
  FRemoteTimer.Enabled := False;
  if FRemoteBox <> nil then
    FRemoteBox.Visible := False;
end;

procedure TfrmMain.ShowRemoteHelp;
type
  { A row: the button, its picture, what it does. }
  TRemoteRow = record
    Button, Pic, Does: string;
  end;
const
  // short: the value column is as wide as the longest (zip 509's long
  // ones wrapped the buttons' names - owner's screenshot 13:47)
  HELP_ROWS: array[0..11] of TRemoteRow = (
    (Button: 'Up'; Pic: 'up'; Does: 'Paragraph back'),
    (Button: 'Down'; Pic: 'down'; Does: 'Paragraph on'),
    (Button: 'Left'; Pic: 'left'; Does: 'Sentence back'),
    (Button: 'Right'; Pic: 'right'; Does: 'Sentence on'),
    (Button: 'OK'; Pic: 'ok'; Does: 'Menu; choose'),
    (Button: 'Play / Pause'; Pic: 'playpause'; Does: 'Play or pause'),
    (Button: 'Back'; Pic: 'back'; Does: 'Close; library'),
    (Button: 'Menu'; Pic: 'menu'; Does: 'The menu'),
    (Button: 'Home'; Pic: 'home'; Does: 'The TV''s home'),
    (Button: 'Rewind'; Pic: 'rewind'; Does: 'Not used yet'),
    (Button: 'Fast forward'; Pic: 'fastforward'; Does: 'Not used yet'),
    (Button: 'Voice'; Pic: 'voice'; Does: 'The TV''s own'));
var
  Items: TArray<TPadMenuItem>;
  I: Integer;
  Room: Single;
begin
  FMenuMode := MODE_CONTROLS;
  FRemoteHelp := True;
  // the setting first (owner 13:47: "Add an option to turn off the
  // on-screen versions" - zip 509 had it below Voice, out of sight),
  // the buttons, Back
  SetLength(Items, Length(HELP_ROWS) + 2);
  SetLength(FRemoteHelpPics, Length(Items));
  if FRemotePresses then
    Items[0] := TPadMenu.Item('Picture at each press', 'On')
  else
    Items[0] := TPadMenu.Item('Picture at each press', 'Off');
  FRemoteHelpPics[0] := '';
  for I := 0 to High(HELP_ROWS) do
  begin
    Items[I + 1] := TPadMenu.Item(HELP_ROWS[I].Button, HELP_ROWS[I].Does);
    // the buttons the reader gets no key for: faded
    Items[I + 1].Dim := (HELP_ROWS[I].Pic = 'home') or (HELP_ROWS[I].Pic = 'rewind') or
      (HELP_ROWS[I].Pic = 'fastforward') or (HELP_ROWS[I].Pic = 'voice');
    FRemoteHelpPics[I + 1] := HELP_ROWS[I].Pic;
  end;
  Items[High(Items)] := TPadMenu.Item('Back');
  FRemoteHelpPics[High(Items)] := '';
  // the menu beside the picture, not over it (owner 13:47): the picture's
  // width and its gaps left free, the box no wider than the rest
  Room := 2 * REMOTE_HELP_EDGE + (ClientHeight * REMOTE_HELP_SHARE - 24) * 0.42 + 24;
  FPadMenu.NextLeftRoom := Room;
  if ClientWidth > 0 then
    FPadMenu.NextWidthShare := (ClientWidth - Room - REMOTE_HELP_EDGE) / ClientWidth;
  PadMenuColors;
  FPadMenu.Show('Remote', Items, 1, PadMenuFoot(False));
  RefreshPadFoot;
  DebugLog(Format('remote: the Remote page (the picture %.0f px wide on the left of %d)', [Room, ClientWidth]));
  RemoteHelpFollow;
end;

procedure TfrmMain.RemoteHelpFollow;
const
  PAD = 12;
var
  I: Integer;
  Pic: string;
  H, W: Single;
begin
  if not FRemoteHelp then
    Exit;
  I := FPadMenu.Selected;
  Pic := 'idle';
  if (I >= 0) and (I <= High(FRemoteHelpPics)) and (FRemoteHelpPics[I] <> '') then
    Pic := FRemoteHelpPics[I];
  // the press picture's box, kept: on the left, REMOTE_HELP_SHARE of the
  // window's height, no words (the row says them)
  ShowRemotePress(Pic, '');
  if (FRemoteBox = nil) or not FRemoteBox.Visible then
    Exit;
  FRemoteTimer.Enabled := False;
  FRemoteText.Visible := False;
  H := ClientHeight * REMOTE_HELP_SHARE;
  W := (H - 2 * PAD) * 0.42 + 2 * PAD;
  FRemoteBox.SetBounds(REMOTE_HELP_EDGE, (ClientHeight - H) / 2, W, H);
end;

procedure TfrmMain.RemoteHelpEnd;
begin
  if not FRemoteHelp then
    Exit;
  FRemoteHelp := False;
  if FRemoteBox <> nil then
    FRemoteBox.Visible := False;
end;

procedure TfrmMain.ToggleRemotePresses;
begin
  FRemotePresses := not FRemotePresses;
  if FRemotePresses then
    FPadMenu.SetValue(0, 'On')
  else
    FPadMenu.SetValue(0, 'Off');
  DebugLog('remote: picture at each press ' + BoolToStr(FRemotePresses, True));
  SaveSettings;
end;

procedure TfrmMain.DownloadWatch(const ABook, ATitle, APlace: string);
const
  PAD = 12;
var
  W: TDownWatch;
begin
  if FDownBox = nil then
  begin
    FDownBox := TRectangle.Create(Self);
    FDownBox.Parent := Self;
    FDownBox.HitTest := False;
    FDownBox.Stroke.Kind := TBrushKind.None;
    FDownBox.Fill.Kind := TBrushKind.Solid;
    FDownBox.Fill.Color := $E0101828;
    FDownBox.XRadius := PAD;
    FDownBox.YRadius := PAD;
    FDownBox.Padding.Rect := RectF(PAD, PAD / 2, PAD, PAD);
    FDownBox.Visible := False;
    FDownTrack := TRectangle.Create(Self);
    FDownTrack.Parent := FDownBox;
    FDownTrack.Align := TAlignLayout.Bottom;
    FDownTrack.HitTest := False;
    FDownTrack.Stroke.Kind := TBrushKind.None;
    FDownTrack.Fill.Color := $FF3A4150;
    FDownTrack.XRadius := 4;
    FDownTrack.YRadius := 4;
    FDownFill := TRectangle.Create(Self);
    FDownFill.Parent := FDownTrack;
    FDownFill.Align := TAlignLayout.Left;
    FDownFill.HitTest := False;
    FDownFill.Stroke.Kind := TBrushKind.None;
    // the readers' amber (the remote's lit button, ReaderTVOS' highlight)
    FDownFill.Fill.Color := $FFFFBE28;
    FDownFill.XRadius := 4;
    FDownFill.YRadius := 4;
    FDownFill.Width := 0;
    FDownText := TLabel.Create(Self);
    FDownText.Parent := FDownBox;
    FDownText.Align := TAlignLayout.Client;
    FDownText.HitTest := False;
    FDownText.StyledSettings := FDownText.StyledSettings - [TStyledSetting.FontColor, TStyledSetting.Size];
    FDownText.TextSettings.FontColor := TAlphaColors.White;
    FDownText.TextSettings.WordWrap := False;
    FDownTimer := TTimer.Create(Self);
    FDownTimer.Enabled := False;
    FDownTimer.Interval := DOWNLOAD_TICK_MS;
    FDownTimer.OnTimer := DownTimerTimer;
  end;
  W := Default(TDownWatch);
  W.Book := ABook;
  W.Title := ATitle;
  W.Place := APlace;
  FDownWatches := FDownWatches + [W];
  // the dialog: the title, where it goes, the bar, Cancel (zip 514)
  if FDownFrame = nil then
  begin
    FDownFrame := TProgressFrame.Create(Self);
    FDownFrame.Parent := Self;
  end;
  ProgressColours(FDownFrame);
  FDownFrame.Start('Downloading', ATitle + ' - to ' + APlace);
  FDownFrame.ShowCancel('Cancel', 'Back: go on in the background', DownFrameCancel);
  FDownFrameBook := ABook;
  DebugLog(Format('download: %s - the bar at the foot shows it (%d downloading)', [ATitle, Length(FDownWatches)]));
  FDownTimer.Enabled := True;
  DownTimerTimer(nil);
end;

procedure TfrmMain.DownloadUnwatch(const ABook: string);
var
  I: Integer;
begin
  for I := High(FDownWatches) downto 0 do
    if SameText(FDownWatches[I].Book, ABook) then
      Delete(FDownWatches, I, 1);
  // its dialog gone (in, failed or cancelled)
  if SameText(ABook, FDownFrameBook) then
    DownDialogHide('')
  else
    DownTimerTimer(nil);
end;

procedure TfrmMain.DownDialogHide(const AWhy: string);
begin
  if AWhy <> '' then
    DebugLog('download: ' + AWhy);
  if FDownFrame <> nil then
    FDownFrame.Finish;
  FDownFrameBook := '';
  DownTimerTimer(nil);
end;

procedure TfrmMain.DownTimerTimer(Sender: TObject);
const
  PAD = 12;
  MB = 1024 * 1024;
var
  I: Integer;
  Done, Total, AllDone, AllTotal: Int64;
  Lines: string;
  FontSize, W, H: Single;
  Shown: Integer;
begin
  if FDownBox = nil then
    Exit;
  if Length(FDownWatches) = 0 then
  begin
    FDownTimer.Enabled := False;
    FDownBox.Visible := False;
    Exit;
  end;
  // a line a book: its title, where it goes, how far; the bar all of them
  // - the one the dialog shows is in the dialog, not the bar (zip 514)
  Lines := '';
  AllDone := 0;
  AllTotal := 0;
  Shown := 0;
  for I := 0 to High(FDownWatches) do
  begin
    StreamDownloadProgress(FDownWatches[I].Book, Done, Total);
    if (FDownFrame <> nil) and FDownFrame.Active and SameText(FDownWatches[I].Book, FDownFrameBook) then
    begin
      if Total > 0 then
        FDownFrame.Step(Done * 100 / Total, Format('%d of %d MB', [Done div MB, Total div MB]));
      Continue;
    end;
    Inc(Shown);
    if Lines <> '' then
      Lines := Lines + sLineBreak;
    if Total > 0 then
      Lines := Lines + Format('Downloading "%s" to %s - %d of %d MB (%d%%)', [FDownWatches[I].Title,
        FDownWatches[I].Place, Done div MB, Total div MB, Done * 100 div Total])
    else
      Lines := Lines + Format('Downloading "%s" to %s', [FDownWatches[I].Title, FDownWatches[I].Place]);
    Inc(AllDone, Done);
    Inc(AllTotal, Total);
  end;
  // all in the dialog: no bar
  if Shown = 0 then
  begin
    FDownBox.Visible := False;
    Exit;
  end;
  FontSize := ClientHeight / 40;
  if FontSize < 14 then
    FontSize := 14;
  FDownText.TextSettings.Font.Size := FontSize;
  FDownText.Text := Lines;
  FDownTrack.Height := FontSize * 0.5;
  // the window's foot, in the middle, most of its width
  W := ClientWidth * 0.7;
  H := Shown * FontSize * 1.5 + FDownTrack.Height + PAD * 2;
  FDownBox.SetBounds((ClientWidth - W) / 2, ClientHeight - H - PAD * 2, W, H);
  if AllTotal > 0 then
    FDownFill.Width := (W - 2 * PAD) * AllDone / AllTotal
  else
    FDownFill.Width := 0;
  FDownBox.Visible := True;
  FDownBox.BringToFront;
end;

procedure TfrmMain.DownFrameCancel(Sender: TObject);
var
  Book: string;
begin
  Book := FDownFrameBook;
  if Book = '' then
    Exit;
  DebugLog('download: Cancel pressed - ' + BookFileName(Book));
  StreamDownloadCancel(Book);
  // the dialog and the bar's line go at once (zip 515: the owner pressed
  // Cancel 14 times at 16:20 while the fetching did not stop); the thread
  // deletes the .part when its fetching ends and tells DownloadBookTo's
  // closure, which says nothing of a cancel
  DownloadUnwatch(Book);
end;

procedure TfrmMain.OpenFailedClear;
begin
  lbToc.Clear;
  BuildNotesMenu;
  View1.Clear;
  Caption := 'EpubReader';
  if FLearn then
    Caption := Caption + LEARN_TITLE;
  UpdateControls;
end;

procedure TfrmMain.OpenFailedSay(const AFileName, AMessage: string);
var
  Why, Title: string;
begin
  // Java's class names are no help to a reader
  Why := StringReplace(AMessage, 'java.io.FileNotFoundException: ', '', [rfReplaceAll]);
  Why := StringReplace(Why, 'java.io.IOException: ', '', [rfReplaceAll]);
  if AFileName <> '' then
    Title := '"' + ChangeFileExt(BookFileName(AFileName), '') + '"'
  else
    Title := 'The book';
  Say('Not opened', Title + ' could not be opened.' + sLineBreak + sLineBreak + Why);
end;

procedure TfrmMain.BookOpenFailed(const AFileName, AMessage: string);
var
  Gone: Boolean;
  I, N: Integer;
  T: string;
begin
  // its file is not there: deleted or moved outside the reader (zip 518,
  // owner 17:05) - Android says ENOENT, a path is simply missing; a
  // streamed book is never taken for gone here (its BookManager decides)
  Gone := not IsStreamName(AFileName) and ((Pos('ENOENT', AMessage) > 0) or
    (Pos('FileNotFound', AMessage) > 0) or (Pos('No such file', AMessage) > 0) or not BookExists(AFileName));
  if not Gone then
  begin
    ShowLibrary;
    OpenFailedSay(AFileName, AMessage);
    Exit;
  end;
  T := ChangeFileExt(BookFileName(AFileName), '');
  N := 0;
  for I := High(FRecent) downto 0 do
    if SameText(FRecent[I].FileName, AFileName) then
    begin
      Delete(FRecent, I, 1);
      Inc(N);
    end;
  DebugLog(Format('open: %s is not there (%s) - taken off the library (%d entry)', [AFileName, AMessage, N]));
  if (FBookFile <> '') and SameText(FBookFile, AFileName) then
    FBookFile := '';
  BuildRecentMenu;
  SaveSettings;
  ShowLibrary;
  Say('Not there any more', Format('"%s" was not found on this %s - deleted, moved or its file damaged. It ' +
    'has been taken off the library.', [T, DeviceWord]));
end;

function TfrmMain.EmptyLibraryTitle(const AShown: string): string;
var
  Listed: Integer;
  Name_, T: string;
  Unread: Boolean;
begin
  Name_ := LibraryName(AShown);
  // Downloaded, empty
  if SameText(AShown, LIBRARY_DOWNLOADED) then
  begin
    DebugLog('library: empty - Downloaded has no books (Select library offered)');
    Exit('Nothing downloaded');
  end;
  // Cached, empty (zip 585)
  if SameText(AShown, LIBRARY_CACHED) then
  begin
    DebugLog('library: empty - Cached has no books (Select library offered)');
    Exit('Nothing cached');
  end;
  // a library whose books are all on this device already (zip 490)
  Listed := LibraryListedCount(AShown);
  if Listed > 0 then
  begin
    DebugLog(Format('library: empty - all %d of %s''s books are this %s''s own, in Downloaded', [Listed, Name_,
      DeviceWord]));
    Exit('No new books in ' + Name_);
  end;
  // BookManager: not heard, or nothing to give
  if SameText(AShown, LIBRARY_BOOKMANAGER) then
  begin
    if not BookManagerUp then
    begin
      DebugLog('library: empty - BookManager not heard');
      Exit('BookManager is not here');
    end;
    DebugLog('library: empty - BookManager lists no books');
    Exit('No books in ' + Name_);
  end;
  // a web library (Public): not answered yet, or listing none
  Unread := False;
  for T in FUnreadTrees do
    if SameText(StreamLibraryOf(T), AShown) then
      Unread := True;
  if Unread then
  begin
    DebugLog('library: empty - ' + Name_ + ' has not answered');
    Exit('No answer from ' + Name_);
  end;
  DebugLog('library: empty - ' + Name_ + ' lists no books');
  Result := 'No books in ' + Name_;
end;

procedure TfrmMain.Say(const ATitle, AText: string);
begin
  DebugLog('said: ' + ATitle + ' - ' + AText);
  if MenuLayout then
    ShowNote(ATitle, AText)
  else
    ShowMessage(AText);
end;

function TfrmMain.DownloadedCount: Integer;
var
  I: Integer;
begin
  // the books Downloaded shows (LibraryHides: the device's own, zip 483)
  Result := 0;
  for I := 0 to High(FRecent) do
    if not IsStreamName(FRecent[I].FileName) then
      Inc(Result);
end;

function TfrmMain.LibraryRows(const AShown: string; ABack: Boolean; out ASel: Integer): TArray<TPadMenuItem>;
var
  I: Integer;
begin
  // the rows alone, each with a few words (zip 499, owner 2026-11-30
  // 12:32: "Select Library is much too wordy - no space to actually see
  // libraries"); the one shown now selected first
  ASel := 0;
  Result := [TPadMenu.Item(LibraryName(LIBRARY_BOOKMANAGER), 'From your own server (if installed)')];
  for I := Low(WEB_LIBRARIES) to High(WEB_LIBRARIES) do
  begin
    Result := Result + [TPadMenu.Item(WEB_LIBRARIES[I].Name, WEB_LIBRARIES[I].About)];
    if SameText(AShown, WEB_LIBRARIES[I].Id) then
      ASel := Length(Result) - 1;
  end;
  // Downloaded: the device's own books, and only there (zip 483); faded
  // when there are none (LibraryChosen does nothing then)
  Result := Result + [TPadMenu.Item('Downloaded', 'Books you''ve copied here')];
  Result[High(Result)].Dim := DownloadedCount = 0;
  if SameText(AShown, LIBRARY_DOWNLOADED) and not Result[High(Result)].Dim then
    ASel := High(Result);
  // Cached: the streamed books kept whole in the cache (zip 585); faded
  // when there are none
  Result := Result + [TPadMenu.Item('Cached', 'Streamed books kept here')];
  Result[High(Result)].Dim := CachedCount = 0;
  if SameText(AShown, LIBRARY_CACHED) and not Result[High(Result)].Dim then
    ASel := High(Result);
  // Choose a books folder: Android's folder picker, the last library row
  // (zip 525, owner 18:43: "Simply make the last option on Select Library
  // dialog Choose Books Folder" - the empty library's box had lost it)
  if BookFolderSupported then
    Result := Result + [TPadMenu.Item('Choose a books folder', 'EPUB books on this ' + DeviceWord)];
  if ABack then
    Result := Result + [TPadMenu.Item('Back')];
end;

function TfrmMain.BookState(const AName: string): TBookState;
var
  T: string;
  There: Boolean;
begin
  // gone? (BookThere before zip 526)
  if not IsBookAddress(AName) then
    // a path: its file, or on a memory card or USB drive taken out - kept
    // (zip 501)
    There := FileExists(AName) or OnMissingVolume(AName)
  // a web library's book while another library is shown: its list is not
  // asked for then - kept (zip 471)
  else if IsWebName(AName) and LibraryHides(AName) then
    There := True
  // not listed yet: not taken for gone
  else if FFolderBookSet = nil then
    There := True
  else
  begin
    // its folder could not be read: not taken for gone - only its own (zip
    // 517, owner 2026-11-30 16:56: "check the files are there rather than
    // rely on some list" - the card 720D-25F6, out for hours, kept every
    // deleted book of the stick in Downloaded)
    There := False;
    if not FFolderBooksOK then
      for T in FUnreadTrees do
        if BookInFolder(AName, T) then
          There := True;
    if not There then
      There := FFolderBookSet.ContainsKey(AName);
  end;
  if not There then
    Exit(bsGone);
  // its card, drive or books folder not there now (zips 492, 501)
  if BookOnAwayVolume(AName) then
    Exit(bsAway);
  // its BookManager or web library not answering (zips 392, 471)
  if IsStreamName(AName) and not StreamReachable(AName) then
    Exit(bsUnreachable);
  Result := bsHere;
end;

procedure TfrmMain.SayNotReadable(const AName: string; AState: TBookState);
var
  Title: string;
begin
  Title := ChangeFileExt(BookFileName(AName), '');
  if AState = bsAway then
  begin
    // a books folder's (its folder not read), or a path on a card or drive
    if IsBookAddress(AName) then
      Say('Not there now', Format('"%s" is in %s, which is not there now (a drive taken out?). Put it back ' +
        'and the book can be read again.', [Title, BookFolderOf(AName)]))
    else
      Say('Not there now', Format('"%s" is on a memory card or USB drive that is not there now. Put it back ' +
        'and the book can be read again.', [Title]));
    Exit;
  end;
  // a web library's: its list has not come this run (zip 471) - asked
  // again now
  if IsWebName(AName) then
  begin
    DebugLog('library: ' + BookFileName(AName) + ' - ' + StreamFolderName(AName) + ' has not answered this run');
    WebLook(True);
    Say('Not reachable now', Format('"%s" is read from the %s on the internet, which has not answered yet. ' +
      'Check this %s''s internet connection - the library is asked again every minute.', [Title,
      StreamFolderName(AName), DeviceWord]));
    Exit;
  end;
  DebugLog('library: ' + BookFileName(AName) + ' - its BookManager is not on the network');
  Say('Not on the network', Format('"%s" is read from %s, which is not running on the network now. Start ' +
    'BookManager on the computer and its books can be read here again.', [Title, StreamFolderName(AName)]));
end;

function TfrmMain.UnavailableHidden(const AName: string): Boolean;
var
  State: TBookState;
begin
  Result := False;
  if not FHideUnavailable then
    Exit;
  // the open book keeps its cover (the way back to it)
  if (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(AName, FBookFile) then
    Exit;
  State := BookState(AName);
  // not sure yet at a start: under its spinner (zip 569), out when
  // LIB_LOOK_MS is over (tmLibLook draws the library again)
  if (State = bsUnreachable) and (TThread.GetTickCount64 - FStartedAt < LIB_LOOK_MS) then
    Exit;
  // its BookManager or web library not answering, its card or drive out.
  // A file that is gone is not this: it is taken off, or shown to be
  Result := State in [bsAway, bsUnreachable];
end;

function TfrmMain.EditionKey(const R: TRecentBook): string;
const
  { What a subtitle begins with: 'Jingo: (Discworld Novel 21) ...', 'Feet
    of Clay:' }
  MARKS: array[0..2] of string = (':', ' (', ' [');
var
  Title, Author: string;
  K, P: Integer;
begin
  Result := '';
  Title := Trim(R.Title);
  for K := Low(MARKS) to High(MARKS) do
  begin
    P := Pos(MARKS[K], Title);
    if P > 1 then
      Title := Trim(Copy(Title, 1, P - 1));
  end;
  Author := AuthorKeyOf(R.Author, R.AuthorSort);
  // a book with no title or no author is never taken for another's
  if (Title = '') or (Author = '') then
    Exit;
  Result := TitleSortOf(Title) + '|' + LowerCase(Author);
end;

function TfrmMain.EditionBetter(AI, AJ: Integer): Boolean;
var
  OpenI, OpenJ, HereI, HereJ, OwnI, OwnJ: Boolean;
begin
  // the open book keeps its cover
  OpenI := (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(FRecent[AI].FileName, FBookFile);
  OpenJ := (EpubUnum1.Book <> nil) and (FBookFile <> '') and SameBookKey(FRecent[AJ].FileName, FBookFile);
  if OpenI <> OpenJ then
    Exit(OpenI);
  // one that can be read now
  HereI := BookState(FRecent[AI].FileName) = bsHere;
  HereJ := BookState(FRecent[AJ].FileName) = bsHere;
  if HereI <> HereJ then
    Exit(HereI);
  // one on this device: its own file, or a whole copy cached
  OwnI := not IsStreamName(FRecent[AI].FileName) or StreamHasCopy(FRecent[AI].FileName);
  OwnJ := not IsStreamName(FRecent[AJ].FileName) or StreamHasCopy(FRecent[AJ].FileName);
  if OwnI <> OwnJ then
    Exit(OwnI);
  // the one read last (its place in the book is the one wanted)
  Result := FRecent[AI].LastOpen > FRecent[AJ].LastOpen;
end;

function TfrmMain.ClockShown: Boolean;
begin
  Result := FTV or (MenuLayout and not TouchBuild);
end;

procedure TfrmMain.tmClockTimer(Sender: TObject);
var
  Time_, Left: string;
  B: TEpubBook;
  I: Integer;
  Show: Boolean;
begin
  Show := ClockShown;
  Time_ := '';
  if Show then
    Time_ := FormatDateTime('hh:nn:ss', Now);
  // the library's top: beside its title, as large
  if (lblLibClock <> nil) and (lblLibTitle <> nil) then
  begin
    if lblLibClock.Visible <> Show then
      lblLibClock.Visible := Show;
    if lblLibClock.Text <> Time_ then
    begin
      lblLibClock.TextSettings.Font.Size := lblLibTitle.TextSettings.Font.Size;
      lblLibClock.TextSettings.FontColor := lblLibTitle.TextSettings.FontColor;
      lblLibClock.Text := Time_;
    end;
  end;
  // the page's foot: the time at its right, the book at its left (the
  // view draws again only when one changed)
  View1.FooterRight := Time_;
  Left := '';
  B := EpubUnum1.Book;
  if B <> nil then
  begin
    Left := B.Title;
    for I := 0 to B.Creators.Count - 1 do
      if I = 0 then
        Left := Left + ' - ' + B.Creators[I]
      else
        Left := Left + ', ' + B.Creators[I];
  end;
  View1.FooterLeft := Left;
end;

function TfrmMain.EditionsShown(const AOrder: TArray<Integer>): TArray<Boolean>;
var
  Best: TDictionary<string, Integer>;
  K, I, J: Integer;
  Key: string;
begin
  SetLength(Result, Length(FRecent));
  for I := 0 to High(Result) do
    Result[I] := True;
  Best := TDictionary<string, Integer>.Create;
  try
    for K := 0 to High(AOrder) do
    begin
      I := AOrder[K];
      // the faint ones too (zip 646): a copy that cannot be read loses to
      // one that can (EditionBetter), and is then in no count
      if (I < 0) or (I > High(FRecent)) or LibraryHides(FRecent[I].FileName) then
        Continue;
      Key := EditionKey(FRecent[I]);
      if Key = '' then
        Continue;
      if not Best.TryGetValue(Key, J) then
      begin
        Best.Add(Key, I);
        Continue;
      end;
      if EditionBetter(I, J) then
      begin
        Result[J] := False;
        Best[Key] := I;
      end
      else
        Result[I] := False;
    end;
  finally
    Best.Free;
  end;
end;

function TfrmMain.CachedCount: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to High(FRecent) do
    if IsStreamName(FRecent[I].FileName) and StreamHasCopy(FRecent[I].FileName) then
      Inc(Result);
end;

function TfrmMain.IsSubMenu(AId: Integer): Boolean;
var
  K: Integer;
begin
  Result := False;
  for K := Low(READER_MENU_SUB) to High(READER_MENU_SUB) do
    if READER_MENU_SUB[K].Parent = AId then
      Exit(True);
end;

procedure TfrmMain.SubMenuBack;
var
  Was: Integer;
begin
  Was := FSubRow - 1;
  FSubRow := 0;
  ShowPadMenu;
  if Was >= 0 then
    SelectMain(Was);
end;

procedure TfrmMain.StepLibColumns(ADelta: Integer);
var
  N: Integer;
begin
  // Auto (0), LIB_COLS_MIN .. LIB_COLS_MAX, and round again
  N := FLibColumns;
  if (N < LIB_COLS_MIN) or (N > LIB_COLS_MAX) then
    N := 0;
  if ADelta >= 0 then
  begin
    if N = 0 then
      N := LIB_COLS_MIN
    else if N >= LIB_COLS_MAX then
      N := 0
    else
      Inc(N);
  end
  else if N = 0 then
    N := LIB_COLS_MAX
  else if N <= LIB_COLS_MIN then
    N := 0
  else
    Dec(N);
  FLibColumns := N;
  if N = 0 then
    DebugLog('library: Columns - Auto')
  else
    DebugLog(Format('library: Columns - %d', [N]));
  SaveSettings;
  if LibraryShowing then
    LayoutLibrary;
end;

procedure TfrmMain.StepReadFont(ADelta: Integer);
var
  Fonts: TArray<string>;
  I, At, N: Integer;
begin
  // Default ('') first, then the fonts found here; the one set that is
  // not found here (settings from another machine) counts as Default
  Fonts := ReaderFonts;
  N := Length(Fonts) + 1;
  At := 0;
  for I := 0 to High(Fonts) do
    if SameText(Fonts[I], FReadFont) then
      At := I + 1;
  if ADelta >= 0 then
    At := (At + 1) mod N
  else
    At := (At + N - 1) mod N;
  if At = 0 then
    FReadFont := ''
  else
    FReadFont := Fonts[At - 1];
  if FReadFont = '' then
    DebugLog('font: Default (Settings'' Font)')
  else
    DebugLog('font: ' + FReadFont + ' (Settings'' Font)');
  SaveSettings;
  // the page behind the menu is laid out anew in it
  View1.FontFamily := FReadFont;
end;

procedure TfrmMain.PadMenuGesture(Sender: TObject; const AGesture: string);
begin
  if AGesture = PADMENU_RIGHT_CLICK then
  begin
    DebugLog('menu: right click - Back');
    PadPress(PAD_BACK);
  end
  else if AGesture = PADMENU_WHEEL_UP then
    FPadMenu.Move(-1)
  else if AGesture = PADMENU_WHEEL_DOWN then
    FPadMenu.Move(1);
end;

function TfrmMain.NarrationStartClip: Integer;
const
  { How far into a new book its narration's start is looked for. }
  START_CLIPS = 500;
  { The audio going back by more than this many seconds is the start. }
  START_BACK_S = 60;
var
  B: TEpubBook;
  J: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (Length(B.Clips) = 0) then
    Exit(-1);
  Result := 0;
  for J := 1 to Min(START_CLIPS, High(B.Clips)) do
    if (B.Clips[J].AudioPath = B.Clips[J - 1].AudioPath) and
      (B.Clips[J].ClipBegin < B.Clips[J - 1].ClipBegin - START_BACK_S) then
      Result := J;
end;

procedure TfrmMain.View1MouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer;
  var Handled: Boolean);
begin
  if TouchBuild then
    Exit;
  PointerUsed;
  // (TEpubView.MouseWheel calls this first and scrolls only when it is
  // left unhandled)
  if FPlaying then
    Handled := True;
end;

procedure TfrmMain.TextMove(AUnit, AStep: Integer);
const
  { Where across the page's middle line a word is looked for. }
  ACROSS: array[0..2] of Single = (0.5, 0.25, 0.75);
var
  B: TEpubBook;
  W, P, K: Integer;
begin
  B := EpubUnum1.Book;
  if (B = nil) or (B.WordCount = 0) then
    Exit;
  W := FTextWord;
  if (W < 0) or (W >= B.WordCount) or (B.Words[W].Document <> View1.Document) then
  begin
    // nothing lit yet, or the page is at another document now (a chapter
    // chosen, the wheel): the sentence in the middle of the page first
    W := -1;
    for K := 0 to High(ACROSS) do
      if W < 0 then
        W := View1.WordAt(View1.Width * ACROSS[K], View1.Height / 2);
    if W < 0 then
      W := CurrentWord;
    if (W < 0) or (W >= B.WordCount) then
      Exit;
    P := UnitStartOf(W, UNIT_SENTENCE);
  end
  else if AStep > 0 then
    P := UnitEndOf(W, AUnit) + 1
  else
  begin
    // its own start first; there already, the one before
    P := UnitStartOf(W, AUnit);
    if (P = W) and (P > 0) then
      P := UnitStartOf(P - 1, AUnit);
  end;
  if (P < 0) or (P >= B.WordCount) then
    Exit;
  FTextWord := P;
  if B.Words[P].Document <> View1.Document then
    View1.ShowDocument(B.Words[P].Document);
  ShowReadHighlight(P, UnitEndOf(P, UNIT_SENTENCE));
  View1.ScrollToWord(P, True);
  SyncToc(P);
end;

end.
