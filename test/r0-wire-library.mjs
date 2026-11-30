// Wire arms for the library types that reach the pinned walks
// (test/r0-wire.mjs): Data.Maybe, Data.Either, Data.Tuple, and
// Data.Map's internal tree, which only the decisions' walk renders as
// constructors (`{"Leaf":[]}`, `{"Node":[height,size,key,value,left,
// right]}`), recording the library's layout as the pin does (PIN001
// step 2 decides its named form). Each arm is [class, name, fields].
import { none, one, two, six } from './r0-wire-fields.mjs';

export const libraryArms = async load => {
  const Maybe = await load('Data.Maybe');
  const Either = await load('Data.Either');
  const Tuple = await load('Data.Tuple');
  const Maps = await load('Data.Map.Internal');
  return {
    'Maybe': [[Maybe.Nothing, 'Nothing', none], [Maybe.Just, 'Just', one]],
    'Either': [[Either.Left, 'Left', one], [Either.Right, 'Right', one]],
    'Tuple': [[Tuple.Tuple, 'Tuple', two]],
    'Map tree': [[Maps.Leaf, 'Leaf', none], [Maps.Node, 'Node', six]]
  };
};
