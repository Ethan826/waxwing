// One W3 run at a time: check.mjs and mutants.mjs write and build the
// same generated directory, so an overlapping run could have Lean prove
// one export after the pins were compared with another. Making a
// directory is atomic, so it is the lock.
import { mkdirSync, rmdirSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const lockDirectory = fileURLToPath(new URL(
  '../composition-proofs/.lake/w3-gate.lock', import.meta.url))
const interrupted = 130

/** Takes the lock for this process, or throws. It is released when the
 * process exits, failures and interrupts included. */
export const takeLock = () => {
  mkdirSync(fileURLToPath(new URL('../composition-proofs/.lake',
    import.meta.url)), { recursive: true })
  try {
    mkdirSync(lockDirectory)
  } catch (error) {
    if (error.code !== 'EEXIST') throw error
    throw new Error(`W3: another run holds ${lockDirectory}; if none is `
      + 'running, a killed run left it: remove it', { cause: error })
  }
  process.on('exit', () => rmdirSync(lockDirectory))
  for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP'])
    process.on(signal, () => process.exit(interrupted))
}
