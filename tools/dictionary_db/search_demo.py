#!/usr/bin/env python3
"""Reference implementation of the app's search (same steps as dictionary_search_service.dart).
Use it to check a freshly built DB:  python3 search_demo.py dictionary.db "ما معنى كلمة كرم"
Optional extra args after the query are 'AI terms' (roots/words the model would return)."""
import sqlite3, sys
from build_db import normalize, headword_key

STOP = set('ما ماذا معني معاني كلمه كلمات لفظ لفظه الفرق فرق بين و او في من عن هو هي هل ما هذه هذا جذر اصل مادة مدخل شرح'.split())
PREFIXES = ['وال', 'بال', 'كال', 'فال', 'لل', 'ال', 'و', 'ف', 'ب', 'ك', 'ل', 'س', 'ي', 'ت', 'ن', 'ا', 'م']
SUFFIXES = ['ون', 'ين', 'ان', 'ات', 'ها', 'هم', 'هن', 'كم', 'نا', 'وا', 'يه', 'ه', 'ي', 'ك', 'ا', 'ت', 'ن']

def derive(stem):
    """Pattern rules: remove augmented letters / restore hollow letters."""
    out = []
    if len(stem) == 3 and stem[1] == 'ا':
        out += [stem[0] + 'و' + stem[2], stem[0] + 'ي' + stem[2]]
    if len(stem) == 4 and stem[1] in 'اوي':
        out.append(stem[0] + stem[2:])
    if len(stem) == 4 and stem[2] in 'اوي':
        out.append(stem[:2] + stem[3])
    if len(stem) == 5 and stem[0] == 'ا' and stem[3] in 'اوي':
        out.append(stem[1:3] + stem[4])
    if len(stem) >= 6 and stem.startswith('است'):
        out.append(stem[3:])
    return out

def candidates(word):
    out = [word]
    def add(c):
        if len(c) < 2 or c in out:
            return
        out.append(c)
        for d in derive(c):
            add(d)
    for d in derive(word):
        add(d)
    for p in [''] + PREFIXES:
        if not word.startswith(p) or len(word) - len(p) < 2:
            continue
        rest = word[len(p):]
        for s in [''] + SUFFIXES:
            if s and (not rest.endswith(s) or len(rest) - len(s) < 2):
                continue
            add(rest[:len(rest) - len(s)] if s else rest)
    # root-like candidates first (closest to 3 letters, generation order kept), raw word stays first
    return [out[0]] + sorted(out[1:], key=lambda c: (abs(len(c) - 3), out.index(c)))

def by_headword(db, key, limit):
    return db.execute('''SELECT e.id, b.name, e.headword, e.text FROM entries e JOIN books b ON b.id=e.book_id
        WHERE e.headword_norm=? ORDER BY b.priority, e.id LIMIT ?''', (key, limit)).fetchall()

def resolve(db, term, limit=4):
    """Exact headword hits (max 2) plus the first root-like candidate (max `limit`) that exists."""
    rows, used = [], []
    exact = by_headword(db, term, limit if len(term) <= 3 else 2)
    if exact:
        rows += exact; used.append(term)
    if len(term) > 3 or not exact:
        for c in candidates(term)[1:]:
            if len(c) > 4:
                continue
            hit = by_headword(db, c, limit)
            if hit:
                rows += [r for r in hit if r not in rows]; used.append(c)
                break
    return used, rows

def full_text(db, words, limit=8):
    words = [w for w in words if len(w) > 1]
    if not words:
        return []
    for joiner in (' AND ', ' OR '):
        q = joiner.join('"%s"' % w for w in words)
        ids = [r[0] for r in db.execute('SELECT rowid FROM entries_fts WHERE entries_fts MATCH ? ORDER BY rank LIMIT ?', (q, limit))]
        if ids:
            return [db.execute('SELECT e.id, b.name, e.headword, e.text FROM entries e JOIN books b ON b.id=e.book_id WHERE e.id=?', (i,)).fetchone() for i in ids]
    return []

def search(db, query, ai_terms=()):
    qwords = [w for w in normalize(query).split() if w not in STOP]
    terms = [headword_key(t) for t in ai_terms] or [headword_key(w) for w in qwords]
    results, used = [], []
    for t in terms:
        u, rows = resolve(db, t)
        if rows:
            used += u; results += [r for r in rows if r not in results]
    if not results:
        seen = {r[0] for r in results}
        results += [r for r in full_text(db, [headword_key(w) for w in qwords]) if r[0] not in seen]
    return used, results[:12]

if __name__ == '__main__':
    db = sqlite3.connect(sys.argv[1])
    used, res = search(db, sys.argv[2], sys.argv[3:])
    print('matched terms:', used)
    for _id, book, hw, text in res:
        print(f'[{book}] {hw}: {text[:110]!r}')
