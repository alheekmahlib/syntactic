#!/usr/bin/env python3
"""
Builds / extends the SQLite dictionary used by the syntactic app (dictionary tab).

One row per dictionary entry (a root or a headword), never per page.

  build : download the chosen datasets and create dictionary.db (+ dictionary.db.zip)
  add   : add one more book from a local .jsonl / .csv file (one entry per line/row)
  remove: remove one book by key
  list  : show the books inside the DB

Requires: python3, pandas, pyarrow   (pip install pandas pyarrow)
The Arabic normalisation here MUST match lib/.../dictionary/data/services/arabic_text.dart.
"""
import argparse, csv, json, os, re, sqlite3, sys, urllib.request, zipfile

SCHEMA_VERSION = 1

# ---------------------------------------------------------------- normalisation
_MARKS = re.compile(r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]')
_NONWORD = re.compile(r'[^\u0621-\u064A0-9a-zA-Z\s]')
_SPACES = re.compile(r'\s+')
_MAP = str.maketrans({'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ٱ': 'ا', 'ى': 'ي', 'ة': 'ه', 'ؤ': 'و', 'ئ': 'ي'})

def normalize(s: str) -> str:
    s = _MARKS.sub('', s or '').translate(_MAP)
    s = _NONWORD.sub(' ', s)
    return _SPACES.sub(' ', s).strip()

def headword_key(s: str) -> str:
    n = normalize(s)
    if n.startswith('ال') and len(n) > 4:
        n = n[2:]
    return n

# ---------------------------------------------------------------- default sources
HF = 'https://huggingface.co/datasets/{repo}/resolve/main/{path}'
SOURCES = {
    # key: (dataset, display name, author, priority, license, source url)
    'lisan':  ('m3ajim', 'لسان العرب', 'ابن منظور', 1, 'CC-BY-NC-4.0', 'https://huggingface.co/datasets/muotaz/m3ajim'),
    'qamus':  ('m3ajim', 'القاموس المحيط', 'الفيروزآبادي', 2, 'CC-BY-NC-4.0', 'https://huggingface.co/datasets/muotaz/m3ajim'),
    'sihah':  ('m3ajim', 'الصحاح في اللغة', 'الجوهري', 3, 'CC-BY-NC-4.0', 'https://huggingface.co/datasets/muotaz/m3ajim'),
    'wasit':  ('m3ajim', 'المعجم الوسيط', 'مجمع اللغة العربية بالقاهرة', 4, 'CC-BY-NC-4.0', 'https://huggingface.co/datasets/muotaz/m3ajim'),
    'asas':   ('roots',  'أساس البلاغة', 'الزمخشري', 5, 'GPL-3.0', 'https://huggingface.co/datasets/MohamedRashad/arabic-roots'),
}
M3AJIM_NAMES = {  # key -> dictionary_name inside muotaz/m3ajim roots.parquet
    'lisan': 'لسان العرب', 'qamus': 'القاموس المحيط',
    'sihah': 'الصّحّاح في اللغة', 'wasit': 'المعجم الوسيط',
}
ROOTS_BOOK_PREFIX = {'asas': 'أساس البلاغة'}  # key -> start of book_name in arabic-roots

def download(url, dest):
    if os.path.exists(dest):
        return dest
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    print('downloading', url)
    urllib.request.urlretrieve(url, dest)
    return dest

# ---------------------------------------------------------------- database
def connect(path):
    db = sqlite3.connect(path)
    db.executescript('''
    PRAGMA journal_mode=OFF; PRAGMA synchronous=OFF;
    CREATE TABLE IF NOT EXISTS meta(k TEXT PRIMARY KEY, v TEXT);
    CREATE TABLE IF NOT EXISTS books(
        id INTEGER PRIMARY KEY, key TEXT UNIQUE, name TEXT, author TEXT,
        priority INTEGER, license TEXT, source TEXT, entries INTEGER DEFAULT 0);
    CREATE TABLE IF NOT EXISTS entries(
        id INTEGER PRIMARY KEY, book_id INTEGER NOT NULL, headword TEXT NOT NULL,
        headword_norm TEXT NOT NULL, text TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS idx_entries_hw ON entries(headword_norm);
    CREATE INDEX IF NOT EXISTS idx_entries_book ON entries(book_id);
    CREATE VIRTUAL TABLE IF NOT EXISTS entries_fts USING fts5(body, content='', tokenize='unicode61');
    ''')
    db.execute("INSERT OR REPLACE INTO meta VALUES('schema', ?)", (str(SCHEMA_VERSION),))
    return db

def fts_text(text, max_chars):
    return normalize(text[:max_chars] if max_chars else text)

def remove_book(db, key, max_chars):
    row = db.execute('SELECT id FROM books WHERE key=?', (key,)).fetchone()
    if not row:
        return
    bid = row[0]
    for eid, text in db.execute('SELECT id, text FROM entries WHERE book_id=?', (bid,)).fetchall():
        db.execute("INSERT INTO entries_fts(entries_fts, rowid, body) VALUES('delete', ?, ?)",
                   (eid, fts_text(text, max_chars)))
    db.execute('DELETE FROM entries WHERE book_id=?', (bid,))
    db.execute('DELETE FROM books WHERE id=?', (bid,))
    db.commit()

def add_book(db, key, name, author, priority, lic, source, rows, max_chars):
    """rows: iterable of (headword, text). Replaces the book if it already exists."""
    remove_book(db, key, max_chars)
    cur = db.execute('INSERT INTO books(key,name,author,priority,license,source) VALUES(?,?,?,?,?,?)',
                     (key, name, author, priority, lic, source))
    bid, n = cur.lastrowid, 0
    for headword, text in rows:
        headword, text = (headword or '').strip(), (text or '').strip()
        if not headword or not text:
            continue
        c = db.execute('INSERT INTO entries(book_id,headword,headword_norm,text) VALUES(?,?,?,?)',
                       (bid, headword, headword_key(headword), text))
        db.execute('INSERT INTO entries_fts(rowid, body) VALUES(?,?)',
                   (c.lastrowid, fts_text(text, max_chars)))
        n += 1
    db.execute('UPDATE books SET entries=? WHERE id=?', (n, bid))
    db.commit()
    print(f'  {name}: {n} entries')

# ---------------------------------------------------------------- commands
def cmd_build(a):
    import pandas as pd
    keys = [k.strip() for k in a.books.split(',')]
    if os.path.exists(a.out):
        os.remove(a.out)
    db = connect(a.out)
    roots = None
    ar = None
    for key in keys:
        if key not in SOURCES:
            sys.exit(f'unknown book key {key}; known: {", ".join(SOURCES)}')
        ds, name, author, prio, lic, src = SOURCES[key]
        if ds == 'm3ajim':
            if roots is None:
                p = download(HF.format(repo='muotaz/m3ajim', path='roots.parquet'), os.path.join(a.cache, 'm3ajim_roots.parquet'))
                roots = pd.read_parquet(p, columns=['dictionary_name', 'root', 'definition'])
            sub = roots[roots.dictionary_name == M3AJIM_NAMES[key]]
            rows = zip(sub.root.tolist(), sub.definition.tolist())
        else:
            if ar is None:
                p = download(HF.format(repo='MohamedRashad/arabic-roots', path='data/train-00000-of-00001.parquet'), os.path.join(a.cache, 'arabic_roots.parquet'))
                ar = pd.read_parquet(p, columns=['root', 'definition', 'book_name'])
            sub = ar[ar.book_name.str.startswith(ROOTS_BOOK_PREFIX[key])]
            rows = zip(sub.root.tolist(), sub.definition.tolist())
        add_book(db, key, name, author, prio, lic, src, rows, a.fts_max_chars)
    finish(db, a)

def read_rows(path, hw_col, text_col):
    if path.endswith('.jsonl'):
        with open(path, encoding='utf-8') as f:
            for line in f:
                if line.strip():
                    o = json.loads(line)
                    yield o[hw_col], o[text_col]
    elif path.endswith('.csv'):
        with open(path, encoding='utf-8', newline='') as f:
            for o in csv.DictReader(f):
                yield o[hw_col], o[text_col]
    else:
        sys.exit('input must be .jsonl or .csv')

def cmd_add(a):
    db = connect(a.out)
    add_book(db, a.key, a.name, a.author, a.priority, a.license, a.source,
             read_rows(a.input, a.headword_col, a.text_col), a.fts_max_chars)
    finish(db, a)

def cmd_remove(a):
    db = connect(a.out)
    remove_book(db, a.key, a.fts_max_chars)
    finish(db, a)

def cmd_list(a):
    db = connect(a.out)
    for r in db.execute('SELECT key,name,author,priority,license,entries FROM books ORDER BY priority'):
        print(r)

def finish(db, a):
    db.execute("INSERT OR REPLACE INTO meta VALUES('fts_max_chars', ?)", (str(a.fts_max_chars),))
    db.execute("INSERT INTO entries_fts(entries_fts) VALUES('optimize')")
    db.commit()
    db.execute('VACUUM')
    db.close()
    zp = a.out + '.zip'
    with zipfile.ZipFile(zp, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        z.write(a.out, os.path.basename(a.out))
    print(f'{a.out}: {os.path.getsize(a.out)/1e6:.1f} MB   {zp}: {os.path.getsize(zp)/1e6:.1f} MB')

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--out', default='dictionary.db')
    ap.add_argument('--cache', default='.cache')
    ap.add_argument('--fts-max-chars', type=int, default=4000,
                    help='only the first N chars of each entry go into the search index (keeps the DB small). 0 = all')
    sub = ap.add_subparsers(dest='cmd', required=True)
    b = sub.add_parser('build'); b.add_argument('--books', default='lisan,qamus,sihah,wasit,asas'); b.set_defaults(f=cmd_build)
    x = sub.add_parser('add')
    x.add_argument('--key', required=True); x.add_argument('--name', required=True)
    x.add_argument('--author', default=''); x.add_argument('--priority', type=int, default=10)
    x.add_argument('--license', default=''); x.add_argument('--source', default='')
    x.add_argument('--input', required=True); x.add_argument('--headword-col', default='headword'); x.add_argument('--text-col', default='text')
    x.set_defaults(f=cmd_add)
    r = sub.add_parser('remove'); r.add_argument('--key', required=True); r.set_defaults(f=cmd_remove)
    l = sub.add_parser('list'); l.set_defaults(f=cmd_list)
    a = ap.parse_args(); a.f(a)

if __name__ == '__main__':
    main()
