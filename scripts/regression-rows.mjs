import { coreRows } from './regression-core.mjs';
import { fnRows } from './regression-fn.mjs';
import { fx008Rows } from './regression-fx008.mjs';
import { fxRows } from './regression-fx.mjs';
import { textRows } from './regression-text.mjs';
import { fx020Rows } from './regression-fx020.mjs';
import { r001Rows } from './regression-r001.mjs';
import { r004Rows } from './regression-r004.mjs';
import { r005Rows } from './regression-r005.mjs';
import { r005bRows } from './regression-r005b.mjs';
import { r005bEndRows } from './regression-r005b-end.mjs';
import { r005bRenderRows } from './regression-r005b-render.mjs';
import { r012Rows } from './regression-r012.mjs';
import { r0Rows } from './regression-r0.mjs';
import { ieRows } from './regression-ie.mjs';
import { growthRows } from './regression-growth.mjs';
import { r0LinksRows } from './regression-r0-links.mjs';
import { r0E10Rows } from './regression-r0-e10.mjs';
import { arithRows } from './regression-arith.mjs';
// Every regression row, in run order: scripts/regression.mjs proves them,
// and scripts/verify-parts.mjs deals their names out to the parts.
export const allRows = [...coreRows, ...fnRows, ...fx008Rows, ...fxRows,
  ...textRows, ...fx020Rows, ...r001Rows, ...r004Rows, ...r005Rows,
  ...r005bRows, ...r005bEndRows, ...r005bRenderRows, ...r012Rows, ...ieRows,
  ...r0Rows, ...growthRows, ...arithRows, ...r0LinksRows,
  ...r0E10Rows];
