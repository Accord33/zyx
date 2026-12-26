// Stands in for @sentry/react-native (see metro.config.js): the same calls, nothing is recorded or sent
export function withScope() {}
export function captureMessage() {}
export function nativeCrash() {}
export async function close() {}
export async function crashedLastRun() {
  return false;
}
