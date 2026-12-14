// epubunum's public library - /slice: part of a book in the bucket served as a file of its own.
//
// A Cloudflare Worker beside the R2 bucket of the public library. It answers
// as BookManager's /slice does (notes/Link-protocol.md 5):
//
//   GET /slice?path=P&offset=N&length=L[&type=T]
//
// = bytes N .. N+L-1 of the book P as a file of its own, of media type T
// (default audio/mp4), "Accept-Ranges: bytes"; a "Range:" header (one range;
// a-b, a-, -n) is RELATIVE TO THE SLICE: 206 + "Content-Range: bytes a-b/L";
// none: 200 and L bytes. HEAD answers the same headers. A player is given
// this address for a chapter's audio stored in the EPUB - no app-own server
// or resource loader needed (ReaderVega on Vega, a web reader on LG /
// Samsung TVs - notes/OtherPlatforms.md 6).
//
// One R2 read per request (Class B), the body streamed through untouched -
// next to no CPU time. Nothing is written; no token, no account: the
// public library is public.
//
// SINCE ZIP 800 IT IS ALSO THE LIBRARY ITSELF (the owner 2026-12-14 12:39:
// "we have a worker - that can cap?"): on the route public.libunum.com/*
// every request goes through here, so the Workers Free plan's 100,000
// requests a day caps the R2 reads (about 3 M a month at most, inside R2's
// free 10 M) - the route set to FAIL CLOSED, or past the limit Cloudflare
// lets requests by to the bucket uncapped. Besides /slice it answers
//
//   GET /library.json       GET /<name>.epub      (HEAD too)
//
// as the bucket's own custom domain did: the object, one "Range:" header
// (a-b, a-, -n) = 206 + "Content-Range: bytes a-b/SIZE", none = 200; ETag,
// Last-Modified, the Content-Type and Cache-Control the upload gave
// (tools/r2_upload.py: application/epub+zip; library.json
// application/json, no-cache). The address the readers know stays the
// same: no reader changes. Anything else: 404 (no listing, no other key).

/** The longest slice served: 1 GiB. */
const MAX_LENGTH = 1073741824;

/** A media type: "type/subtype" with no parameters. */
const MEDIA_TYPE = /^[A-Za-z0-9.+-]+\/[A-Za-z0-9.+-]+$/;

/**
 * The CORS headers every answer carries (a web reader on a TV is a page of
 * another origin - notes/OtherPlatforms.md 6), with any others.
 * @param {Record<string, string>} more the other headers.
 * @returns {Record<string, string>} all of them.
 */
function withCors(more) {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Expose-Headers': 'Content-Range, Content-Length, Accept-Ranges, ETag',
    ...more,
  };
}

/**
 * A short plain-text answer.
 * @param {number} status the status.
 * @param {string} message the text.
 * @param {Record<string, string>} [more] other headers.
 * @returns {Response} the answer.
 */
function text(status, message, more = {}) {
  return new Response(message + '\n', {
    status,
    headers: withCors({'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'no-store', ...more}),
  });
}

/**
 * A whole number from the query ("" or anything else = NaN).
 * @param {string | null} value the text.
 * @returns {number} the number.
 */
function whole(value) {
  return value !== null && /^\d{1,15}$/.test(value) ? Number(value) : NaN;
}

/**
 * The book's key in the bucket, if it is one this Worker may serve: an
 * .epub, no leading "/", no "..", no backslash.
 * @param {string} path the path asked for.
 * @returns {string} the key, or '' when refused.
 */
function bookKey(path) {
  if (!path || path.startsWith('/') || path.includes('\\') || !/\.epub$/i.test(path)) {
    return '';
  }
  if (path.split('/').some((part) => part === '' || part === '.' || part === '..')) {
    return '';
  }
  return path;
}

/**
 * The part of the slice a Range header asks for (one range only, relative to
 * the slice): its first and last byte, or null for the whole slice (no
 * header, or one this does not read - several ranges, another unit).
 * @param {string | null} header the Range header.
 * @param {number} length the slice's length.
 * @returns {{first: number, last: number} | null | 'unsatisfiable'} the part.
 */
function rangeOf(header, length) {
  const m = header ? /^bytes=(\d*)-(\d*)$/.exec(header.trim()) : null;
  if (!m || (m[1] === '' && m[2] === '')) {
    return null;
  }
  if (m[1] === '') {
    // the last n bytes
    const n = Number(m[2]);
    if (n === 0) {
      return 'unsatisfiable';
    }
    return {first: Math.max(0, length - n), last: length - 1};
  }
  const first = Number(m[1]);
  const last = m[2] === '' ? length - 1 : Math.min(Number(m[2]), length - 1);
  if (first >= length || last < first) {
    return 'unsatisfiable';
  }
  return {first, last};
}

/**
 * The key of a whole file this Worker serves from the root: library.json
 * or a book (bookKey's rules).
 * @param {string} pathname the address's path, still URL-encoded.
 * @returns {string} the key, or '' when refused.
 */
function fileKey(pathname) {
  let path;
  try {
    path = decodeURIComponent(pathname.replace(/^\//, ''));
  } catch (e) {
    return '';
  }
  return path === 'library.json' ? path : bookKey(path);
}

/**
 * A Range header read for a whole file whose size is not known yet: R2's
 * range for it, or null for the whole file (no header, or one this does
 * not read), or 'unsatisfiable'.
 * @param {string | null} header the Range header.
 * @returns {{offset: number, length?: number} | {suffix: number} | null | 'unsatisfiable'} the range.
 */
function fileRange(header) {
  const m = header ? /^bytes=(\d*)-(\d*)$/.exec(header.trim()) : null;
  if (!m || (m[1] === '' && m[2] === '')) {
    return null;
  }
  if (m[1] === '') {
    const n = Number(m[2]);
    return n === 0 ? 'unsatisfiable' : {suffix: n};
  }
  const first = Number(m[1]);
  if (m[2] === '') {
    return {offset: first};
  }
  const last = Number(m[2]);
  return last < first ? 'unsatisfiable' : {offset: first, length: last - first + 1};
}

/**
 * The headers of a whole file's answer.
 * @param {R2Object} object the object (head or get).
 * @param {string} key its key.
 * @param {number} length the bytes sent.
 * @returns {Record<string, string>} the headers.
 */
function fileHeaders(object, key, length) {
  const meta = object.httpMetadata || {};
  const headers = withCors({
    'Content-Type': meta.contentType || (key.endsWith('.json') ? 'application/json' : 'application/epub+zip'),
    'Accept-Ranges': 'bytes',
    'Content-Length': String(length),
    ETag: object.httpEtag,
    'Last-Modified': object.uploaded.toUTCString(),
  });
  if (meta.cacheControl) {
    headers['Cache-Control'] = meta.cacheControl;
  }
  return headers;
}

/**
 * GET or HEAD of a whole file: library.json or a book.
 * @param {Request} request the request.
 * @param {{LIBRARY: R2Bucket}} env the bucket's binding.
 * @param {string} key the file's key.
 * @returns {Promise<Response>} the answer.
 */
async function serveFile(request, env, key) {
  let range = fileRange(request.headers.get('Range'));
  if (range === 'unsatisfiable') {
    const object = await env.LIBRARY.head(key);
    if (!object) {
      return text(404, 'not found');
    }
    return text(416, 'range not satisfiable', {'Content-Range': `bytes */${object.size}`});
  }
  if (request.method === 'HEAD') {
    const object = await env.LIBRARY.head(key);
    if (!object) {
      return text(404, 'not found');
    }
    const part = range ? resolve(range, object.size) : null;
    if (part === 'unsatisfiable') {
      return text(416, 'range not satisfiable', {'Content-Range': `bytes */${object.size}`});
    }
    return answer(null, object, key, part);
  }
  let object;
  try {
    object = await env.LIBRARY.get(key, range ? {range} : {});
  } catch (e) {
    // R2: a range past the end throws, its message ending "(10039)" - the
    // size looked up and the range cut to it (HTTP: a last byte past the
    // end means the end), or 416 when it starts past the end
    if (!range || !String(e && e.message).includes('10039')) {
      throw e;
    }
    const head = await env.LIBRARY.head(key);
    if (!head) {
      return text(404, 'not found');
    }
    const part = resolve(range, head.size);
    if (part === 'unsatisfiable') {
      return text(416, 'range not satisfiable', {'Content-Range': `bytes */${head.size}`});
    }
    range = {offset: part.first, length: part.last - part.first + 1};
    object = await env.LIBRARY.get(key, {range});
  }
  if (!object) {
    return text(404, 'not found');
  }
  const part = range ? resolve(range, object.size) : null;
  if (part === 'unsatisfiable') {
    if (object.body) {
      await object.body.cancel();
    }
    return text(416, 'range not satisfiable', {'Content-Range': `bytes */${object.size}`});
  }
  return answer(object.body, object, key, part);
}

/**
 * The first and last byte an R2 range means in a file of a size.
 * @param {{offset: number, length?: number} | {suffix: number}} range the range.
 * @param {number} size the file's size.
 * @returns {{first: number, last: number} | 'unsatisfiable'} the bytes.
 */
function resolve(range, size) {
  if ('suffix' in range) {
    return size === 0 ? 'unsatisfiable' : {first: Math.max(0, size - range.suffix), last: size - 1};
  }
  if (range.offset >= size) {
    return 'unsatisfiable';
  }
  const last = range.length === undefined ? size - 1 : Math.min(range.offset + range.length - 1, size - 1);
  return {first: range.offset, last};
}

/**
 * A whole file's answer: 200 and all of it, or 206 and the part.
 * @param {ReadableStream | null} body the bytes (null for HEAD).
 * @param {R2Object} object the object.
 * @param {string} key its key.
 * @param {{first: number, last: number} | null} part the part, null = all.
 * @returns {Response} the answer.
 */
function answer(body, object, key, part) {
  const length = part ? part.last - part.first + 1 : object.size;
  const headers = fileHeaders(object, key, length);
  if (part) {
    headers['Content-Range'] = `bytes ${part.first}-${part.last}/${object.size}`;
  }
  return new Response(body, {status: part ? 206 : 200, headers});
}

export default {
  /**
   * One request.
   * @param {Request} request the request.
   * @param {{LIBRARY: R2Bucket}} env the bucket's binding.
   * @returns {Promise<Response>} the answer.
   */
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: withCors({
          'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
          'Access-Control-Allow-Headers': 'Range',
          'Access-Control-Max-Age': '86400',
        }),
      });
    }
    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return text(405, 'GET or HEAD only', {Allow: 'GET, HEAD, OPTIONS'});
    }
    if (!url.pathname.endsWith('/slice')) {
      // the library itself (since zip 800): library.json and the books
      const file = fileKey(url.pathname);
      return file ? serveFile(request, env, file) : text(404, 'not found');
    }
    const key = bookKey(url.searchParams.get('path') || '');
    const offset = whole(url.searchParams.get('offset'));
    const length = whole(url.searchParams.get('length'));
    const type = url.searchParams.get('type') || 'audio/mp4';
    if (!key) {
      return text(400, 'path: a book of the library (an .epub) is wanted');
    }
    if (!Number.isFinite(offset) || !Number.isFinite(length) || length < 1 || length > MAX_LENGTH) {
      return text(400, 'offset and length: whole numbers, length 1 to 1 GiB');
    }
    if (!MEDIA_TYPE.test(type)) {
      return text(400, 'type: a media type such as audio/mp4');
    }

    const part = rangeOf(request.headers.get('Range'), length);
    if (part === 'unsatisfiable') {
      return text(416, 'range not satisfiable', {'Content-Range': `bytes */${length}`});
    }
    const first = part ? part.first : 0;
    const last = part ? part.last : length - 1;
    const headers = withCors({
      'Content-Type': type,
      'Accept-Ranges': 'bytes',
      'Content-Length': String(last - first + 1),
      // a book made again gets other offsets - the same address is the same bytes
      'Cache-Control': 'public, max-age=86400',
    });
    if (part) {
      headers['Content-Range'] = `bytes ${first}-${last}/${length}`;
    }
    const status = part ? 206 : 200;

    if (request.method === 'HEAD') {
      const object = await env.LIBRARY.head(key);
      if (!object) {
        return text(404, 'no such book');
      }
      if (offset + length > object.size) {
        return text(416, 'the slice goes past the book', {'Content-Range': `bytes */${length}`});
      }
      return new Response(null, {status, headers});
    }

    let object;
    try {
      object = await env.LIBRARY.get(key, {range: {offset: offset + first, length: last - first + 1}});
    } catch (e) {
      // R2: a range it cannot satisfy throws, its message ending "(10039)"
      if (String(e && e.message).includes('10039')) {
        return text(416, 'the slice goes past the book', {'Content-Range': `bytes */${length}`});
      }
      throw e;
    }
    if (!object) {
      return text(404, 'no such book');
    }
    if (offset + length > object.size) {
      if (object.body) {
        await object.body.cancel();
      }
      return text(416, 'the slice goes past the book', {'Content-Range': `bytes */${length}`});
    }
    return new Response(object.body, {status, headers});
  },
};
