// The Lean modules that join the elements: groups of elements, then the
// corpus `C` with `W3 C`. Two levels keep both the nesting and the
// imports of one module to some tens.

/** Elements joined in one group module. */
export const elementsPerGroup = 50
const listType = 'List (Problem × List MObl × Pkg)'
const nested = (names, one, end) => names.reduceRight((rest, name) =>
  one(name, rest), end)

/** A group of element names: their list `C` and `W3 C`. */
export const groupText = names => [
  `def C : ${listType} :=`,
  `  [${names.map(name => `${name}.element`).join(',\n  ')}]`,
  'theorem w3 : W3 C :=',
  `  ${nested(names, (name, rest) => `w3_cons ${name}.w3 (${rest})`,
    'w3_nil')}`].join('\n')

/** The corpus: the groups' lists joined, `W3` on them, and the number of
 * elements, which the kernel counts. */
export const rootText = (groups, count) => [
  `def C : ${listType} :=`,
  `  ${nested(groups, (name, rest) => `${name}.C ++ (${rest})`, '[]')}`,
  'theorem w3 : W3 C :=',
  `  ${nested(groups, (name, rest) => `w3_append ${name}.w3 (${rest})`,
    'w3_nil')}`,
  `theorem size : C.length = ${count} := by decide +kernel`].join('\n')
