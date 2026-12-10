// The canonical decoder (test/r0-canonical-decoder.mjs `decoderOf`) over
// this checkout's output/, for the callers that read only its values:
// `canonicalOf` (test/r0-canonical.mjs, behind problems.json) and one
// recorded type, variable or path in canonical form. Importing this
// module loads this checkout's build; a caller given a loader (a
// regression probe's, test/r0-online-support.mjs,
// test/r0-witness-support.mjs) imports `decoderOf` from
// test/r0-canonical-decoder.mjs instead, which loads nothing itself
// (PIN004, correction F1).
import { decoderOf } from './r0-canonical-decoder.mjs';

const outputLoad = name => import(`../output/${name}/index.js`);
export const { canonicalOf, decodeType, decodeVar, decodePath } =
  await decoderOf(outputLoad);
