// Wire arms for the library types that reach the pinned walks
// (test/r0-wire.mjs): Data.Maybe, Data.Either, Data.Tuple, and
// Data.Map's internal tree. Every walk writes a Data.Map as [key, value]
// pairs (owner ruling 3), so the tree's arms only classify its nodes as
// the pairs are read; the legacy decisions' walk
// (test/r0-wire-legacy.mjs) writes them as constructors, as the
// historical pin did. Each arm is [class, wire name, field names].
import { none } from './r0-wire-fields.mjs';

export const libraryArms = async load => {
  const Maybe = await load('Data.Maybe');
  const Either = await load('Data.Either');
  const Tuple = await load('Data.Tuple');
  const Maps = await load('Data.Map.Internal');
  return {
    'Maybe': [[Maybe.Nothing, 'Nothing', none],
      [Maybe.Just, 'Just', ['value']]],
    'Either': [[Either.Left, 'Left', ['value']],
      [Either.Right, 'Right', ['value']]],
    'Tuple': [[Tuple.Tuple, 'Tuple', ['first', 'second']]],
    'Map tree': [[Maps.Leaf, 'Leaf', none], [Maps.Node, 'Node',
      ['height', 'size', 'key', 'value', 'left', 'right']]]
  };
};
