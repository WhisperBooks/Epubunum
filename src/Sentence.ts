// ReaderWebOS - epubunum's reader for LG TVs (webOS).
//
// WHERE A SENTENCE ENDS - the one rule (zip 26): the sentence's words
// (Book.makeSentences: Left / Right by sentence, Highlighting's sentence)
// and Keep the screen on's pause (Book.nextSentencePause) all ask here.
//
// Epubunum's EpubEndsSentence (lib/Epub.Layout.pas, the other readers'),
// to the letter: closing quotes and brackets after the stop passed over;
// ".", "!" or "?" ends a sentence - not after one of its 14 abbreviations
// (Mr. Mrs. Ms. Dr. St. Jr. Sr. Mt. vs. Prof. Rev. Capt. Col. Gen.), an
// opening quote or bracket before one passed over, nor after an initial
// ("J."). Before zip 26 this reader had only ".", "!" or "?".
//
// AND ONE MORE (zip 26 - the owner, 2026-12-14 15:03: "throughout his
// transfer to I.F. to American government" was split at "I.F.", on
// Android too): A FULL STOP WITH A LOWER-CASE WORD AFTER IT ENDS NOTHING.
// Owed to Epubunum's EpubEndsSentence (its caller has the next word),
// so that all the readers split alike.

/** Abbreviations that end with a full stop inside a sentence (EpubEndsSentence's). */
const ABBREVIATIONS = ['mr.', 'mrs.', 'ms.', 'dr.', 'st.', 'jr.', 'sr.', 'mt.', 'vs.', 'prof.', 'rev.', 'capt.',
  'col.', 'gen.'];
/** What may close after the stop: quotes, brackets, an asterisk (EpubEndsSentence's, the curly ones and >> with them). */
const CLOSERS = /["')\]}*\u2019\u201d\u00bb]+$/;
/** What may open before a word: quotes and brackets. */
const OPENERS = /^["'(\[\u2018\u201c\u00ab]+/;

/**
 * Whether a word ends its sentence.
 * @param word the word, and what follows it up to the next word (its full
 *   stop may be after its own tag - Creator's way).
 * @param next the next word ('' or null when none, or another block).
 * @returns the answer.
 */
export function endsSentence(word: string, next: string | null): boolean {
  let w = word.replace(/\s+$/, '');
  // closing quotes and brackets after the stop: '."', '?)', a curly quote
  w = w.replace(CLOSERS, '');
  const last = w.slice(-1);
  if (last !== '.' && last !== '!' && last !== '?') {
    return false;
  }
  if (last === '.') {
    // an opening quote before an abbreviation: '"Mr.'
    const bare = w.toLowerCase().replace(/^\s+/, '').replace(OPENERS, '');
    if (ABBREVIATIONS.indexOf(bare) >= 0) {
      return false;
    }
    // an initial: 'J.'
    if (bare.length === 2 && bare[0] >= 'a' && bare[0] <= 'z') {
      return false;
    }
    // (zip 26) a lower-case word after it: the sentence goes on - "to I.F. to American"
    const after = (next || '').replace(/^\s+/, '').replace(OPENERS, '');
    const first = after.charAt(0);
    if (first && first !== first.toUpperCase() && first === first.toLowerCase()) {
      return false;
    }
  }
  return true;
}
