/-
Prints what the built W3 corpus theorem rests on, for the gate
(research/effects-w3/lean-run.mjs reads it): what the theorem states,
each element theorem its proof reaches and whether that proof uses
`Checked.unread` (the element is outside the claim), and the axioms.
Each list ends with its length, so a report that is cut short or left
out fails. It reads the built proof terms, not the generated text.
Run in research/composition-proofs, after `lake build Effects.W3.Corpus`.
-/
import Lean
import Effects.W3.Corpus

open Lean

/-- The constants a declaration's value names. -/
def usedBy (env : Environment) (n : Name) : Array Name :=
  match env.find? n with
  | some (.thmInfo t) => t.value.getUsedConstants
  | some (.defnInfo d) => d.value.getUsedConstants
  | _ => #[]

/-- The theorems called `w3` that `n`'s proof names. -/
def joined (env : Environment) (n : Name) : Array Name :=
  (usedBy env n).filter fun c => c matches .str _ "w3"

/-- Whether an element's proof names `Checked.unread`, in itself or in a
declaration of the element's own namespace. -/
partial def unread (env : Environment) (space : Name) (todo : List Name)
    (seen : NameSet) : Bool :=
  match todo with
  | [] => false
  | n :: rest =>
      if n == ``Effects.W3Gate.Checked.unread then true
      else if seen.contains n || !(space.isPrefixOf n) then
        unread env space rest seen
      else unread env space ((usedBy env n).toList ++ rest) (seen.insert n)

run_cmd do
  let env ← getEnv
  let root := `Effects.W3.Corpus.w3
  let some info := env.find? root | throwError "no corpus theorem"
  IO.println s!"statement {info.type}"
  let elements := (joined env root).flatMap (joined env)
  for element in elements do
    let outside := unread env element.getPrefix [element] {}
    IO.println s!"element {element} {if outside then "unread" else "read"}"
  IO.println s!"elements {elements.size}"
  let axioms ← Elab.Command.liftCoreM (collectAxioms root)
  for used in axioms do
    IO.println s!"axiom {used}"
  IO.println s!"axioms {axioms.size}"
