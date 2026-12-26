// A package map as the Lean model's trie `NT` (Effects.Model.Index):
// key 0 at the root, an odd key k in the left child at (k - 1) / 2, an
// even one in the right child at (k - 2) / 2. A node exists exactly on
// the path to some key. The model's `completeI` builds the same shape,
// and its equality `idxBEq` compares shapes, so an index drawn any other
// way would fail the check (fast-checker review, item (f)).

const half = 2
/** An entry is a map's [key, Lean text of its image]. A repeated key
 * throws, since no trie holds two images at one key. */
export const trieOf = entries => {
  if (entries.length === 0) return null
  const here = entries.filter(([key]) => key === 0)
  if (here.length > 1) throw new Error('a package key is repeated')
  const child = side => trieOf(entries.filter(([key]) =>
    key > 0 && (key - 1) % half === side).map(([key, value]) =>
    [Math.floor((key - 1) / half), value]))
  return { value: here.length === 0 ? null : here[0][1],
    left: child(0), right: child(1) }
}

const sizeOf = trie => trie === null ? 0
  : 1 + sizeOf(trie.left) + sizeOf(trie.right)

/** A trie as a Lean term. A subtrie of more than `limit` nodes becomes
 * its own definition through `define(text)`, which returns its name, so
 * that no one term is too deep or slow for Lean to read. */
export const trieText = (trie, limit, define) => {
  if (trie === null) return '.leaf'
  const value = trie.value === null ? 'none' : `(some ${trie.value})`
  const childText = child => {
    const text = trieText(child, limit, define)
    return sizeOf(child) > limit ? define(text) : text
  }
  return `(.node ${value} ${childText(trie.left)} ${childText(trie.right)})`
}
