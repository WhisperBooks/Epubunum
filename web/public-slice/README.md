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

| File | What it is |
|---|---|
| `src/index.js` | the Worker |
| `wrangler.toml` | its name, the bucket's binding, the route |

## What it answers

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

## Trying it

A book's audio: its offset and length are in the reader's log (Vega:
"sound: <file> at <offset>, <size> MB"); any range works for a first try:

    curl -I "https://public.libunum.com/slice?path=a-christmas-carol.epub&offset=0&length=1000"
    curl -s -r 0-9 "https://public.libunum.com/slice?path=a-christmas-carol.epub&offset=0&length=1000" -o - | xxd

The first: 200, `Content-Length: 1000`, `Accept-Ranges: bytes`. The
second: 206, ten bytes, starting `50 4b 03 04` (the EPUB's ZIP header).
