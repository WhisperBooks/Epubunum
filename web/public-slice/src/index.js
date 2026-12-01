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
    'Access-Control-Expose-Headers': 'Content-Range, Content-Length, Accept-Ranges',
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
      return text(404, 'not found');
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
