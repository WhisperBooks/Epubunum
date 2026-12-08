(* @abstract(Bonjour (DNS-SD over multicast DNS): BookManager says where it
  is as a service of type _epubunum._tcp, and the iPhone / iPad reader
  finds it - no address typed, and no multicast entitlement: Apple's own
  mDNS responder does the multicast, not the app.)

  Owner 2026-11-28 10:07 "yes + bonjour"; Apple refused the multicast
  entitlement with "use Bonjour instead" (CLAUDE.md, Reminders).

  @unorderedList(
    @item(@bold(Windows) (@link(TBonjourAdvert)): Windows' own DNS-SD,
      DnsServiceRegister in dnsapi.dll (Windows 10 1809 and later; looked
      up at run time, so an older Windows starts and says it cannot). The
      service: "BookManager on PC._epubunum._tcp.local", the server's
      port, TXT app / id / v. Deregistered at the end (a goodbye on the
      network: the reader drops it at once).)
    @item(@bold(iOS) (@link(TBonjourBrowser)): Apple's C API (dns_sd.h -
      DNSServiceBrowse, DNSServiceResolve, DNSServiceGetAddrInfo) from
      libSystem by dlsym, as every Apple API here (CLAUDE.md: raw calls);
      plain C, no Objective-C, no delegates. Its own thread waits on the
      API's socket (poll) and runs the callbacks; what it finds,
      'address:port' a service, goes to the window's thread. The app's
      Info.plist needs NSBonjourServices = (_epubunum._tcp) - else iOS 14
      on answers NoAuth (-65555) - and the Local Network question
      answered yes - else PolicyDenied (-65570).))

  Linux and macOS: later (nothing here does anything there yet). *)
unit uBonjour;

interface

uses
  System.SysUtils, System.Classes;

const
  { The service type BookManager is advertised as (DNS-SD; at most 15
    characters before ._tcp). }
  BONJOUR_TYPE = '_epubunum._tcp';
  { Its domain (multicast DNS). }
  BONJOUR_DOMAIN = 'local';
  { While no address is found the browse is started again this often (ms;
    zip 437), and a name heard without an address resolved again (zip
    438): iOS's own queries back off to a minute and more, and a
    BookManager started after the reader was found 68 s late (zip 434's
    log). A new browse asks at once. }
  BONJOUR_AGAIN_MS = 10000;

type
  { What a TBonjourBrowser found, all of it each time it changes:
    'address:port' a service ('192.168.1.63:47821'); empty when nothing
    is found any more. }
  TBonjourFoundEvent = procedure(const AFound: TArray<string>) of object;

  { BookManager on the network as a Bonjour service, while it lives
    (Windows; elsewhere it does nothing and says so in State). Made on the
    window's thread. }
  TBonjourAdvert = class
  private
    { What happened, for the log. }
    FState: string;
    {$IFDEF MSWINDOWS}
    { The instance Windows made of the service (DnsServiceConstructInstance;
      nil = none). }
    FInstance: Pointer;
    { The register request (kept: deregistration takes the same one). }
    FRequest: Pointer;
    { What the completion callback sees (allocated; left behind when
      Windows does not answer the deregistration in time, so a late
      callback finds it). }
    FSignal: Pointer;
    { Registered (DnsServiceRegister took it). }
    FRegistered: Boolean;
    {$ENDIF}
  public
    { Advertises the service at once.
      @param(AName  the instance's name: "BookManager on PC" (dots
        become hyphens - DNS-SD reads a dot as a label's end))
      @param(APort  the port it serves on (TLinkServer.Port))
      @param(AKeys  the TXT record's keys ('app', 'id', 'v'))
      @param(AValues  their values, in the same order) }
    constructor Create(const AName: string; APort: Integer; const AKeys, AValues: TArray<string>);
    { Deregisters (waits up to 2 s for Windows to say it is done). }
    destructor Destroy; override;
    { 'advertised as "BookManager on PC._epubunum._tcp.local" on port
      47821', or why not. }
    property State: string read FState;
  end;

  { Looks for _epubunum._tcp services while it lives (iOS; elsewhere its
    thread ends at once, saying so in the log). }
  TBonjourBrowser = class(TThread)
  private
    { Told what is found (the window's thread). }
    FOnFound: TBonjourFoundEvent;
    { LookAgain was called: the browse is started again at once. }
    FLookAgain: Boolean;
    {$IFDEF IOS}
    { The services heard, by their names ("BookManager on PC") -
      kept while they are on the network. }
    FNames: TArray<string>;
    { Each one's interface (FNames' order). }
    FIfs: TArray<Cardinal>;
    { Each one's addresses as 'address:port' (FNames' order; empty until
      resolved). }
    FAddrs: TArray<TArray<string>>;
    { The names heard since the last round, to resolve. }
    FAdded: TArray<string>;
    { Their interfaces. }
    FAddedIfs: TArray<Cardinal>;
    { The names gone since the last round. }
    FGone: TArray<string>;
    { The resolve's answer: the host's name ('' = none yet). }
    FResHost: string;
    { Its port (host order). }
    FResPort: Integer;
    { The addresses' answer (IPv4, dotted). }
    FResAddrs: TArray<string>;
    { The addresses' answer is complete (no more coming). }
    FResDone: Boolean;
    { Every answer to the address question as it came, for the log (zip
      757): an address, one left out and why, or an error. }
    FResSeen: TArray<string>;
    { What was reported last (OnFound only on a change). }
    FSaid: TArray<string>;
    { Waits until the reference's socket has something (or AMs ms, or
      the thread is ended) and runs its callbacks.
      @returns(@true when something came) }
    function Pump(ARef: Pointer; AMs: Integer): Boolean;
    { Resolves the service AName (its host and port), then the host's
      IPv4 addresses: FAddrs of entry AIndex. A few seconds at most. }
    procedure Resolve(AIndex: Integer);
    { Reports every service's addresses when they changed (OnFound queued
      with its own copies). }
    procedure Report;
    {$ENDIF}
  protected
    { Browses until ended. }
    procedure Execute; override;
  public
    { Starts browsing at once.
      @param(AOnFound  told what is found, on the window's thread) }
    constructor Create(AOnFound: TBonjourFoundEvent);
    { The browse started again now (it asks the network at once) - Get
      books from BookManager with nothing found yet. Any thread. }
    procedure LookAgain;
  end;

implementation

uses
  {$IFDEF MSWINDOWS}
  Winapi.Windows,
  {$ENDIF}
  {$IFDEF IOS}
  Posix.Dlfcn,
  {$ENDIF}
  uDebugLog;

{$IFDEF MSWINDOWS}
type
  { DNS_SERVICE_INSTANCE (windns.h). }
  PDnsServiceInstance = ^TDnsServiceInstance;
  { DNS_SERVICE_INSTANCE: one service. }
  TDnsServiceInstance = record
    { "name._type._tcp.local". }
    pszInstanceName: PWideChar;
    { The host's name ("PC.local"). }
    pszHostName: PWideChar;
    { Its IPv4 address (network order; nil = Windows' own). }
    ip4Address: PCardinal;
    { Its IPv6 address (nil). }
    ip6Address: Pointer;
    { The port. }
    wPort: Word;
    { SRV priority. }
    wPriority: Word;
    { SRV weight. }
    wWeight: Word;
    { TXT entries. }
    dwPropertyCount: Cardinal;
    { Their keys. }
    keys: PPWideChar;
    { Their values. }
    values: PPWideChar;
    { The interface (0 = all). }
    dwInterfaceIndex: Cardinal;
  end;

  { DNS_SERVICE_REGISTER_COMPLETE: Windows says a (de)registration is
    done - on a thread of its own. }
  TDnsServiceRegisterComplete = procedure(Status: Cardinal; pQueryContext: Pointer;
    pInstance: PDnsServiceInstance); stdcall;

  { DNS_SERVICE_REGISTER_REQUEST. }
  PDnsServiceRegisterRequest = ^TDnsServiceRegisterRequest;
  { DNS_SERVICE_REGISTER_REQUEST: what to register and who is told. }
  TDnsServiceRegisterRequest = record
    { DNS_QUERY_REQUEST_VERSION1. }
    Version: Cardinal;
    { 0 = every interface. }
    InterfaceIndex: Cardinal;
    { The service. }
    pServiceInstance: PDnsServiceInstance;
    { Told when done. }
    pRegisterCompletionCallback: TDnsServiceRegisterComplete;
    { Passed to it. }
    pQueryContext: Pointer;
    { Not used. }
    hCredentials: THandle;
    { Unicast DNS too (no: multicast only). }
    unicastEnabled: LongBool;
  end;

  { DnsServiceConstructInstance. }
  TDnsServiceConstructInstance = function(pServiceName, pHostName: PWideChar; pIp4: PCardinal; pIp6: Pointer;
    wPort, wPriority, wWeight: Word; dwPropertiesCount: Cardinal; keys, values: PPWideChar): PDnsServiceInstance;
    stdcall;
  { DnsServiceRegister / DnsServiceDeRegister. }
  TDnsServiceRegister = function(pRequest: PDnsServiceRegisterRequest; pCancel: Pointer): Cardinal; stdcall;
  { DnsServiceFreeInstance. }
  TDnsServiceFreeInstance = procedure(pInstance: PDnsServiceInstance); stdcall;

  { What the completion callback sees (the advert may be gone by then). }
  PAdvertSignal = ^TAdvertSignal;
  { What the completion callback sees. }
  TAdvertSignal = record
    { Set at each completion. }
    Done: THandle;
    { The service's name, for the log. }
    Name: string;
    { 1 = registering, 2 = deregistering. }
    Stage: Integer;
    { The instance the request carries: not freed by the callback. }
    Mine: PDnsServiceInstance;
    { Completions so far (1 = registered, 2 = deregistered too). }
    Came: Integer;
  end;

const
  { DNS_QUERY_REQUEST_VERSION1. }
  DNS_QUERY_REQUEST_VERSION1 = 1;
  { DnsServiceRegister's "on its way" (DNS_REQUEST_PENDING). }
  DNS_REQUEST_PENDING = 9506;

var
  { dnsapi.dll's (0 = not loaded yet or not there). }
  GDnsApi: HMODULE;
  { Its DnsServiceConstructInstance (nil = this Windows has none). }
  GConstruct: TDnsServiceConstructInstance;
  { Its DnsServiceRegister. }
  GRegister: TDnsServiceRegister;
  { Its DnsServiceDeRegister. }
  GDeRegister: TDnsServiceRegister;
  { Its DnsServiceFreeInstance. }
  GFreeInstance: TDnsServiceFreeInstance;

{ dnsapi.dll's DNS-SD functions (Windows 10 1809 on).
  @returns(@true when all four are there) }
function LoadDnsSd: Boolean;
begin
  if GDnsApi = 0 then
  begin
    GDnsApi := LoadLibrary('dnsapi.dll');
    if GDnsApi <> 0 then
    begin
      @GConstruct := GetProcAddress(GDnsApi, 'DnsServiceConstructInstance');
      @GRegister := GetProcAddress(GDnsApi, 'DnsServiceRegister');
      @GDeRegister := GetProcAddress(GDnsApi, 'DnsServiceDeRegister');
      @GFreeInstance := GetProcAddress(GDnsApi, 'DnsServiceFreeInstance');
    end;
  end;
  Result := Assigned(GConstruct) and Assigned(GRegister) and Assigned(GDeRegister) and Assigned(GFreeInstance);
end;

{ Windows' answer to a (de)registration (its own thread): logged, the
  instance it hands back freed when it is not the request's, the waiter
  told. }
procedure RegisterComplete(Status: Cardinal; pQueryContext: Pointer; pInstance: PDnsServiceInstance); stdcall;
var
  S: PAdvertSignal;
begin
  S := PAdvertSignal(pQueryContext);
  if S = nil then
    Exit;
  if S.Stage = 1 then
  begin
    if Status = 0 then
      DebugLog('bonjour: "' + S.Name + '" is on the network')
    else
      DebugLog(Format('bonjour: "%s" was not registered (error %d)', [S.Name, Status]));
  end;
  if (pInstance <> nil) and (pInstance <> S.Mine) and Assigned(GFreeInstance) then
    GFreeInstance(pInstance);
  AtomicIncrement(S.Came);
  SetEvent(S.Done);
end;

{ The computer's DNS host name ('PC'; '' when not known). }
function DnsHostName: string;
var
  Buf: array [0 .. 255] of WideChar;
  N: Cardinal;
begin
  N := Length(Buf);
  if GetComputerNameEx(ComputerNameDnsHostname, @Buf[0], N) then
    SetString(Result, PWideChar(@Buf[0]), N)
  else
    Result := '';
end;
{$ENDIF}

constructor TBonjourAdvert.Create(const AName: string; APort: Integer; const AKeys, AValues: TArray<string>);
{$IFDEF MSWINDOWS}
var
  Full, Host: string;
  Keys, Values: TArray<PWideChar>;
  I: Integer;
  Req: PDnsServiceRegisterRequest;
  S: PAdvertSignal;
  R: Cardinal;
{$ENDIF}
begin
  inherited Create;
  {$IFDEF MSWINDOWS}
  if not LoadDnsSd then
  begin
    FState := 'not advertised: this Windows has no DNS-SD (DnsServiceRegister - Windows 10 1809 and later)';
    Exit;
  end;
  Full := AName.Replace('.', '-') + '.' + BONJOUR_TYPE + '.' + BONJOUR_DOMAIN;
  Host := DnsHostName;
  if Host = '' then
  begin
    FState := 'not advertised: this computer''s host name is not known';
    Exit;
  end;
  Host := Host + '.' + BONJOUR_DOMAIN;
  SetLength(Keys, Length(AKeys));
  SetLength(Values, Length(AKeys));
  for I := 0 to High(AKeys) do
  begin
    Keys[I] := PWideChar(AKeys[I]);
    if I <= High(AValues) then
      Values[I] := PWideChar(AValues[I])
    else
      Values[I] := PWideChar('');
  end;
  // Windows copies the strings; its own addresses for the host
  if Length(Keys) = 0 then
    FInstance := GConstruct(PWideChar(Full), PWideChar(Host), nil, nil, APort, 0, 0, 0, nil, nil)
  else
    FInstance := GConstruct(PWideChar(Full), PWideChar(Host), nil, nil, APort, 0, 0, Length(Keys), @Keys[0],
      @Values[0]);
  if FInstance = nil then
  begin
    FState := Format('not advertised: DnsServiceConstructInstance failed (error %d)', [GetLastError]);
    Exit;
  end;
  New(S);
  S.Done := CreateEvent(nil, False, False, nil);
  S.Name := Full;
  S.Stage := 1;
  S.Mine := FInstance;
  S.Came := 0;
  FSignal := S;
  New(Req);
  FillChar(Req^, SizeOf(Req^), 0);
  Req.Version := DNS_QUERY_REQUEST_VERSION1;
  Req.InterfaceIndex := 0;
  Req.pServiceInstance := FInstance;
  Req.pRegisterCompletionCallback := RegisterComplete;
  Req.pQueryContext := S;
  Req.unicastEnabled := False;
  FRequest := Req;
  R := GRegister(Req, nil);
  if R = DNS_REQUEST_PENDING then
  begin
    FRegistered := True;
    FState := Format('advertised as "%s" (host %s) on port %d', [Full, Host, APort]);
  end
  else
    FState := Format('not advertised: DnsServiceRegister failed (error %d)', [R]);
  {$ELSE}
  FState := 'not advertised: Bonjour is advertised from Windows only so far';
  {$ENDIF}
end;

destructor TBonjourAdvert.Destroy;
{$IFDEF MSWINDOWS}
var
  S: PAdvertSignal;
  Answered: Boolean;
{$ENDIF}
begin
  {$IFDEF MSWINDOWS}
  S := PAdvertSignal(FSignal);
  Answered := True;
  if FRegistered then
  begin
    // the registration's own answer first (closing at once after the
    // start), so the next one is the deregistration's
    if S.Came < 1 then
      WaitForSingleObject(S.Done, 2000);
    // the goodbye on the network; Windows answers on its thread
    S.Stage := 2;
    ResetEvent(S.Done);
    if GDeRegister(PDnsServiceRegisterRequest(FRequest), nil) = DNS_REQUEST_PENDING then
      Answered := WaitForSingleObject(S.Done, 2000) = WAIT_OBJECT_0;
    if Answered then
      DebugLog('bonjour: "' + S.Name + '" taken off the network')
    else
      DebugLog('bonjour: "' + S.Name + '" - Windows did not confirm its end in 2 s');
  end;
  // a callback still to come finds its signal and its instance: both left
  // behind then (a few bytes, once, at the end)
  if Answered then
  begin
    if FInstance <> nil then
      GFreeInstance(FInstance);
    if FRequest <> nil then
      Dispose(PDnsServiceRegisterRequest(FRequest));
    if S <> nil then
    begin
      CloseHandle(S.Done);
      Dispose(S);
    end;
  end;
  {$ENDIF}
  inherited;
end;

{$IFDEF IOS}
type
  { DNSServiceBrowseReply (dns_sd.h). }
  TDnsBrowseReply = procedure(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
    serviceName, regtype, replyDomain: MarshaledAString; context: Pointer); cdecl;
  { DNSServiceResolveReply (the port in network order). }
  TDnsResolveReply = procedure(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
    fullname, hosttarget: MarshaledAString; port, txtLen: Word; txtRecord: Pointer; context: Pointer); cdecl;
  { DNSServiceGetAddrInfoReply (address: a struct sockaddr). }
  TDnsAddrReply = procedure(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
    hostname: MarshaledAString; address: Pointer; ttl: Cardinal; context: Pointer); cdecl;
  { DNSServiceBrowse. }
  TDnsBrowse = function(out sdRef: Pointer; flags, interfaceIndex: Cardinal; regtype, domain: MarshaledAString;
    callBack: TDnsBrowseReply; context: Pointer): Integer; cdecl;
  { DNSServiceResolve. }
  TDnsResolve = function(out sdRef: Pointer; flags, interfaceIndex: Cardinal; name, regtype,
    domain: MarshaledAString; callBack: TDnsResolveReply; context: Pointer): Integer; cdecl;
  { DNSServiceGetAddrInfo. }
  TDnsGetAddrInfo = function(out sdRef: Pointer; flags, interfaceIndex, protocol: Cardinal;
    hostname: MarshaledAString; callBack: TDnsAddrReply; context: Pointer): Integer; cdecl;
  { DNSServiceRefSockFD. }
  TDnsSockFD = function(sdRef: Pointer): Integer; cdecl;
  { DNSServiceProcessResult. }
  TDnsProcess = function(sdRef: Pointer): Integer; cdecl;
  { DNSServiceRefDeallocate. }
  TDnsDeallocate = procedure(sdRef: Pointer); cdecl;
  { poll (poll.h). }
  TPoll = function(fds: Pointer; nfds: Cardinal; timeout: Integer): Integer; cdecl;
  { struct pollfd. }
  TPollFd = record
    { The socket. }
    fd: Integer;
    { What is waited for. }
    events: SmallInt;
    { What came. }
    revents: SmallInt;
  end;

const
  { kDNSServiceFlagsMoreComing. }
  DNS_FLAGS_MORE_COMING = $1;
  { kDNSServiceFlagsAdd. }
  DNS_FLAGS_ADD = $2;
  { kDNSServiceProtocol_IPv4. }
  DNS_PROTOCOL_IPV4 = $1;
  { kDNSServiceErr_NoAuth: no NSBonjourServices for the type in Info.plist. }
  DNS_ERR_NO_AUTH = -65555;
  { kDNSServiceErr_PolicyDenied: the Local Network question answered no. }
  DNS_ERR_POLICY_DENIED = -65570;
  { POLLIN. }
  POLL_IN = $1;
  { AF_INET (BSD). }
  AF_INET_BSD = 2;

var
  { libSystem's DNSServiceBrowse (nil = not looked up / not there). }
  GBrowse: TDnsBrowse;
  { DNSServiceResolve. }
  GResolve: TDnsResolve;
  { DNSServiceGetAddrInfo. }
  GGetAddrInfo: TDnsGetAddrInfo;
  { DNSServiceRefSockFD. }
  GSockFD: TDnsSockFD;
  { DNSServiceProcessResult. }
  GProcess: TDnsProcess;
  { DNSServiceRefDeallocate. }
  GDeallocate: TDnsDeallocate;
  { poll. }
  GPoll: TPoll;

{ libSystem's dns_sd functions and poll, by dlsym (CLAUDE.md: the handle
  is a NativeUInt).
  @returns(@true when all are there) }
function LoadDnsSd: Boolean;
var
  Lib: NativeUInt;
begin
  if not Assigned(GBrowse) then
  begin
    Lib := dlopen(MarshaledAString(UTF8String('/usr/lib/libSystem.B.dylib')), RTLD_LAZY);
    if Lib <> 0 then
    begin
      @GBrowse := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceBrowse')));
      @GResolve := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceResolve')));
      @GGetAddrInfo := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceGetAddrInfo')));
      @GSockFD := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceRefSockFD')));
      @GProcess := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceProcessResult')));
      @GDeallocate := dlsym(Lib, MarshaledAString(UTF8String('DNSServiceRefDeallocate')));
      @GPoll := dlsym(Lib, MarshaledAString(UTF8String('poll')));
    end;
  end;
  Result := Assigned(GBrowse) and Assigned(GResolve) and Assigned(GGetAddrInfo) and Assigned(GSockFD) and
    Assigned(GProcess) and Assigned(GDeallocate) and Assigned(GPoll);
end;

{ What a dns_sd error means, for the log. }
function DnsErrorText(AError: Integer): string;
begin
  case AError of
    DNS_ERR_NO_AUTH:
      Result := Format('error %d - not allowed: the app''s Info.plist has no NSBonjourServices for %s',
        [AError, BONJOUR_TYPE]);
    DNS_ERR_POLICY_DENIED:
      Result := Format('error %d - Local Network is off for EpubReader (Settings > Privacy & Security > ' +
        'Local Network)', [AError]);
  else
    Result := Format('error %d', [AError]);
  end;
end;

{ A service came or went (the browser's thread, inside Pump). }
procedure BrowseReply(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
  serviceName, regtype, replyDomain: MarshaledAString; context: Pointer); cdecl;
var
  B: TBonjourBrowser;
  Name: string;
begin
  B := TBonjourBrowser(context);
  if errorCode <> 0 then
  begin
    DebugLog('bonjour: browsing - ' + DnsErrorText(errorCode));
    Exit;
  end;
  Name := UTF8ToString(serviceName);
  if flags and DNS_FLAGS_ADD <> 0 then
  begin
    B.FAdded := B.FAdded + [Name];
    B.FAddedIfs := B.FAddedIfs + [interfaceIndex];
  end
  else
    B.FGone := B.FGone + [Name];
end;

{ A service's host and port (the browser's thread, inside Pump). }
procedure ResolveReply(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
  fullname, hosttarget: MarshaledAString; port, txtLen: Word; txtRecord: Pointer; context: Pointer); cdecl;
var
  B: TBonjourBrowser;
begin
  B := TBonjourBrowser(context);
  if (errorCode <> 0) or (B.FResHost <> '') then
    Exit;
  B.FResHost := UTF8ToString(hosttarget);
  // network order
  B.FResPort := (port shr 8) or ((port and $FF) shl 8);
end;

{ A host's address (the browser's thread, inside Pump). }
procedure AddrReply(sdRef: Pointer; flags, interfaceIndex: Cardinal; errorCode: Integer;
  hostname: MarshaledAString; address: Pointer; ttl: Cardinal; context: Pointer); cdecl;
var
  B: TBonjourBrowser;
  P: PByte;
  A: string;
begin
  B := TBonjourBrowser(context);
  if errorCode <> 0 then
    B.FResSeen := B.FResSeen + [Format('%s on interface %d', [DnsErrorText(errorCode), interfaceIndex])]
  else if (flags and DNS_FLAGS_ADD <> 0) and (address <> nil) then
  begin
    // struct sockaddr_in (BSD): sin_len, sin_family, sin_port, sin_addr
    P := PByte(address);
    if P[1] = AF_INET_BSD then
    begin
      A := Format('%d.%d.%d.%d', [P[4], P[5], P[6], P[7]]);
      if (A <> '0.0.0.0') and not A.StartsWith('169.254.') then
      begin
        B.FResAddrs := B.FResAddrs + [A];
        B.FResSeen := B.FResSeen + [Format('%s on interface %d', [A, interfaceIndex])];
      end
      else
        B.FResSeen := B.FResSeen + [Format('%s on interface %d (link-local - not used)', [A, interfaceIndex])];
    end
    else
      B.FResSeen := B.FResSeen + [Format('family %d on interface %d (not IPv4 - not used)', [P[1],
        interfaceIndex])];
  end;
  if flags and DNS_FLAGS_MORE_COMING = 0 then
    B.FResDone := True;
end;
{$ENDIF}

constructor TBonjourBrowser.Create(AOnFound: TBonjourFoundEvent);
begin
  FOnFound := AOnFound;
  FreeOnTerminate := False;
  inherited Create(False);
end;

{$IFDEF IOS}
function TBonjourBrowser.Pump(ARef: Pointer; AMs: Integer): Boolean;
var
  Fd: TPollFd;
  Left, Step: Integer;
begin
  Result := False;
  Fd.fd := GSockFD(ARef);
  if Fd.fd < 0 then
    Exit;
  Left := AMs;
  while (Left > 0) and not Terminated do
  begin
    Step := Left;
    if Step > 250 then
      Step := 250;
    Fd.events := POLL_IN;
    Fd.revents := 0;
    if (GPoll(@Fd, 1, Step) > 0) and (Fd.revents and POLL_IN <> 0) then
    begin
      GProcess(ARef);
      Exit(True);
    end;
    Dec(Left, Step);
  end;
end;

procedure TBonjourBrowser.Resolve(AIndex: Integer);
var
  Ref: Pointer;
  Err, I: Integer;
  Name: string;
  Addrs: TArray<string>;
begin
  Name := FNames[AIndex];
  FResHost := '';
  FResPort := 0;
  Err := GResolve(Ref, 0, FIfs[AIndex], MarshaledAString(UTF8String(Name)),
    MarshaledAString(UTF8String(BONJOUR_TYPE)), MarshaledAString(UTF8String(BONJOUR_DOMAIN + '.')), ResolveReply,
    Self);
  if Err <> 0 then
  begin
    DebugLog(Format('bonjour: "%s" not resolved - %s', [Name, DnsErrorText(Err)]));
    Exit;
  end;
  try
    I := 0;
    while (FResHost = '') and (I < 20) and not Terminated do
    begin
      Pump(Ref, 250);
      Inc(I);
    end;
  finally
    GDeallocate(Ref);
  end;
  if FResHost = '' then
  begin
    DebugLog(Format('bonjour: "%s" - no host or port in 5 s', [Name]));
    Exit;
  end;
  FResAddrs := nil;
  FResDone := False;
  FResSeen := nil;
  // the host's addresses on EVERY interface (0), not only the one the
  // service was heard on (zip 757: the iPad, cabled to the Mac for its
  // build, heard the Mac's BookManager first on the cable's own link -
  // 169.254 addresses only, left out - and never asked on its Wi-Fi)
  Err := GGetAddrInfo(Ref, 0, 0, DNS_PROTOCOL_IPV4, MarshaledAString(UTF8String(FResHost)), AddrReply, Self);
  if Err <> 0 then
  begin
    DebugLog(Format('bonjour: "%s" at %s:%d - its address not found - %s', [Name, FResHost, FResPort,
      DnsErrorText(Err)]));
    Exit;
  end;
  try
    I := 0;
    while not FResDone and (I < 12) and not Terminated do
    begin
      Pump(Ref, 250);
      Inc(I);
    end;
  finally
    GDeallocate(Ref);
  end;
  Addrs := nil;
  for I := 0 to High(FResAddrs) do
    Addrs := Addrs + [Format('%s:%d', [FResAddrs[I], FResPort])];
  FAddrs[AIndex] := Addrs;
  if Length(Addrs) = 0 then
  begin
    // what came, so the next miss explains itself (zip 757)
    if Length(FResSeen) = 0 then
      FResSeen := ['nothing in 3 s'];
    DebugLog(Format('bonjour: "%s" at %s:%d (heard on interface %d) - no IPv4 address for it: %s', [Name,
      FResHost, FResPort, FIfs[AIndex], string.Join('; ', FResSeen)]));
  end
  else
    DebugLog(Format('bonjour: found "%s" at %s (%s)', [Name, string.Join(', ', Addrs), FResHost]));
end;

procedure TBonjourBrowser.Report;
var
  All: TArray<string>;
  A: string;
  I, J: Integer;
  Same: Boolean;
  Event: TBonjourFoundEvent;
begin
  All := nil;
  for I := 0 to High(FAddrs) do
    for A in FAddrs[I] do
    begin
      Same := False;
      for J := 0 to High(All) do
        if SameText(All[J], A) then
          Same := True;
      if not Same then
        All := All + [A];
    end;
  Same := Length(All) = Length(FSaid);
  if Same then
    for I := 0 to High(All) do
      if not SameText(All[I], FSaid[I]) then
        Same := False;
  if Same then
    Exit;
  FSaid := All;
  // its own copies: the handler and the list (CLAUDE.md, queued closures)
  Event := FOnFound;
  if Assigned(Event) then
    TThread.Queue(nil,
      procedure
      begin
        Event(All);
      end);
end;
{$ENDIF}

procedure TBonjourBrowser.LookAgain;
begin
  FLookAgain := True;
end;

procedure TBonjourBrowser.Execute;
{$IFDEF IOS}
var
  Ref: Pointer;
  Err, I, J: Integer;
  Name: string;
  Known, Asked, Found: Boolean;
  Started: UInt64;
{$ENDIF}
begin
  {$IFDEF IOS}
  if not LoadDnsSd then
  begin
    DebugLog('bonjour: not looking - this system has no DNSServiceBrowse');
    Exit;
  end;
  Err := GBrowse(Ref, 0, 0, MarshaledAString(UTF8String(BONJOUR_TYPE)),
    MarshaledAString(UTF8String(BONJOUR_DOMAIN + '.')), BrowseReply, Self);
  if Err <> 0 then
  begin
    DebugLog('bonjour: not looking - ' + DnsErrorText(Err));
    Exit;
  end;
  DebugLog('bonjour: looking for ' + BONJOUR_TYPE + ' (BookManager) on the network');
  Started := TThread.GetTickCount64;
  try
    while not Terminated do
    begin
      // asked to, or no address found for a while: a new browse, which
      // asks the network at once (zip 437) - and a name heard without an
      // address resolved again (zip 438: the iPad heard the name of a
      // BookManager closed before - kept by iOS - and its resolve ran out
      // a second after the new one started)
      Asked := FLookAgain;
      Found := False;
      for I := 0 to High(FAddrs) do
        if Length(FAddrs[I]) > 0 then
          Found := True;
      if Asked or (not Found and (TThread.GetTickCount64 - Started >= BONJOUR_AGAIN_MS)) then
      begin
        FLookAgain := False;
        GDeallocate(Ref);
        Ref := nil;
        Err := GBrowse(Ref, 0, 0, MarshaledAString(UTF8String(BONJOUR_TYPE)),
          MarshaledAString(UTF8String(BONJOUR_DOMAIN + '.')), BrowseReply, Self);
        if Err <> 0 then
        begin
          Ref := nil;
          DebugLog('bonjour: not looking any more - ' + DnsErrorText(Err));
          Exit;
        end;
        if Asked then
          DebugLog('bonjour: looking again (asked)');
        for I := 0 to High(FNames) do
          if Length(FAddrs[I]) = 0 then
          begin
            DebugLog('bonjour: "' + FNames[I] + '" resolved again');
            Resolve(I);
          end;
        Report;
        Started := TThread.GetTickCount64;
      end;
      if not Pump(Ref, 1000) then
        Continue;
      // the names gone, then the new ones resolved
      for Name in FGone do
        for I := High(FNames) downto 0 do
          if SameText(FNames[I], Name) then
          begin
            DebugLog('bonjour: "' + Name + '" left the network');
            Delete(FNames, I, 1);
            Delete(FIfs, I, 1);
            Delete(FAddrs, I, 1);
          end;
      FGone := nil;
      for J := 0 to High(FAdded) do
      begin
        Known := False;
        for I := 0 to High(FNames) do
          if SameText(FNames[I], FAdded[J]) then
          begin
            Known := True;
            // heard again with no address found last time: tried again
            if Length(FAddrs[I]) = 0 then
              Resolve(I);
          end;
        if Known then
          Continue;
        FNames := FNames + [FAdded[J]];
        FIfs := FIfs + [FAddedIfs[J]];
        SetLength(FAddrs, Length(FNames));
        Resolve(High(FNames));
      end;
      FAdded := nil;
      FAddedIfs := nil;
      Report;
    end;
  finally
    if Ref <> nil then
      GDeallocate(Ref);
  end;
  {$ELSE}
  DebugLog('bonjour: not looking - browsing is on iOS only so far');
  {$ENDIF}
end;

end.
