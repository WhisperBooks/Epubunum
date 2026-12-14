# The public library's /slice - a Cloudflare Worker

The public library (Public: free LibriVox read-along books) is a list
(`library.json`) and its EPUBs in the R2 bucket `librivox-library`, read by
HTTPS byte ranges (notes/Link-protocol.md 10). A book's audio is STORED in
the EPUB; BookManager hands a player the part where it lies by `/slice`,
the bucket alone cannot. This Worker is that `/slice` for the public library,
so a player can play a chapter's audio straight from an address - the Vega
reader (no app-own server there without native code) and a web reader on LG
and Samsung TVs (notes/OtherPlatforms.md 6a). The Apple TV and the Delphi
reader need no change: they keep their own ways.

SINCE ZIP 800 THE WORKER IS THE LIBRARY'S ONLY WAY IN (the owner 2026-12-14
12:39: "we have a worker - that can cap?"): its route is the whole of
`public.libunum.com/*`, and besides `/slice` it serves `library.json` and the
books as the bucket's custom domain did (below). Every read then goes through
the Worker, and the Workers FREE plan's 100,000 requests a day (the account's,
reset at midnight UTC) is a HARD CAP on the R2 reads - about 3 M a month at
most, inside R2's free 10 M - with no change to any reader (the same address).
The route MUST be FAIL CLOSED: past the limit, "fail open" lets requests by to
the bucket as if there were no Worker (uncapped); "fail closed" answers
Cloudflare's error 1027 until midnight UTC. 100,000 requests of 512 KiB is
about 50 GB a day (War and Peace downloaded whole about 27 times). Workers Paid
($5 a month) has no daily limit and a real spending limit, if it gets tight.

| File | What it is |
|---|---|
| `src/index.js` | the Worker |
| `wrangler.toml` | its name, the bucket's binding, the route |

## What it answers

    GET  /library.json        GET  /<name>.epub        (HEAD too; since zip 800)

- The object, as the bucket's custom domain gave it: ONE `Range:` header
  (`a-b`, `a-`, `-n`) = 206 and `Content-Range: bytes a-b/SIZE` (a last byte
  past the end means the end), none = 200 and all of it; 416 for a range
  starting past the end; `ETag`, `Last-Modified`, and the `Content-Type` and
  `Cache-Control` the upload gave (tools/r2_upload.py: application/epub+zip;
  library.json application/json, no-cache). Anything else - the root, any
  other name - 404: no listing, no other key. One R2 read a request (two or
  three only for a range past the end).

    GET  /slice?path=P&offset=N&length=L[&type=T]
    HEAD /slice?...

- Bytes N .. N+L-1 of the book P (its key in the bucket, an `.epub`) as a
  file of its own, `Content-Type` T (default `audio/mp4`), `Accept-Ranges:
  bytes` - as BookManager's /slice (notes/Link-protocol.md 5).
- A `Range:` header (ONE range: `a-b`, `a-`, `-n`) is RELATIVE TO THE
  SLICE: 206 and `Content-Range: bytes a-b/L`; none: 200 and L bytes.
- 400: no `.epub` path, a path with `..` or a leading `/`, offset / length
  not whole numbers (length 1 to 1 GiB), a type not `type/subtype`.
  404: no such book. 416: a range the slice cannot give, or a slice past
  the book's end.
- Every answer: `Access-Control-Allow-Origin: *` (a web reader is a page of
  another origin); OPTIONS answers the preflight (`Range` allowed).
- `Cache-Control: public, max-age=86400`: a book made again gets other
  offsets, so an address always means the same bytes.
- No token, no account; nothing written. One R2 read (Class B) a request,
  the body streamed through untouched.

## Costs (Cloudflare's pages, read 2026-12-01)

- Workers FREE plan: 100,000 requests a day, 10 ms CPU a request, no bill -
  past the limit it stops answering until the next day. Streaming a body
  through uses next to no CPU: check the Worker's CPU time on its Metrics
  page after the first plays.
- R2: 10 million Class B reads a month free, then $0.36 a million; egress
  through Workers free. A budget alert (Manage Account > Billing > Billable
  Usage) warns by e-mail; it does not stop anything.
- Later, if wanted: the Worker as the library's ONLY way in (the bucket's
  public access off) - then a Workers spending limit (or the free plan's
  daily limit) caps the R2 reads too. The Apple TV and the Delphi reader
  would then read the books through it (a new address: a release each).

## Putting it up

With Wrangler (Node.js needed), in `C:\src\epubunum\web\public-slice`:

    npx wrangler login
    npx wrangler deploy

Run them on the Mac (it has Node.js; any folder holding these files).
`login` opens the browser (the Cloudflare account that has the bucket).
DEPLOYED 2026-12-01 20:05 (zip 544): https://epubunum-public-slice.libunum.workers.dev
(the account's workers.dev subdomain: libunum).
`deploy` prints where the Worker answers. If it refuses the route on
`public.libunum.com`, delete the `routes` line in `wrangler.toml`, deploy
again, and use the `workers.dev` address it prints.

Or in the dashboard: Workers & Pages > Create a Worker (any name, e.g.
`epubunum-public-slice`) > edit its code, paste `src/index.js`, deploy;
its Settings: a binding, R2 bucket, name `LIBRARY`, bucket
`librivox-library`; a route `public.libunum.com/slice*` (or keep its
workers.dev address).

## Zip 800's deploy (the Mac, in the folder with these files)

    npx wrangler deploy

It should list the route `public.libunum.com/*` (and drop `/slice*`). Then in
the dashboard: Workers & Pages > epubunum-public-slice > Settings > Domains &
Routes > the route `public.libunum.com/*` > FAIL CLOSED. Then:

    curl -sI https://public.libunum.com/library.json
    curl -s -r 0-3 https://public.libunum.com/war-and-peace.epub -o - | xxd

The first: 200 and `access-control-expose-headers: Content-Range,
Content-Length, Accept-Ranges, ETag` - THE WORKER ANSWERED (the bucket's own
answer has no such header; without it the route is not in front of the bucket
and nothing is capped). The second: `50 4b 03 04`. Then a reader: Public's
books listed, one played. To go back: the route `public.libunum.com/slice*`
again (git's wrangler.toml before zip 800) and deploy - the bucket's custom
domain answers the rest as before.

## Trying it

A book's audio: its offset and length are in the reader's log (Vega:
"sound: <file> at <offset>, <size> MB"); any range works for a first try:

    curl -I "https://public.libunum.com/slice?path=a-christmas-carol.epub&offset=0&length=1000"
    curl -s -r 0-9 "https://public.libunum.com/slice?path=a-christmas-carol.epub&offset=0&length=1000" -o - | xxd

The first: 200, `Content-Length: 1000`, `Accept-Ranges: bytes`. The
second: 206, ten bytes, starting `50 4b 03 04` (the EPUB's ZIP header).
