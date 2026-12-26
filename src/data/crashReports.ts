// Personal build: diagnostics are always off (no Sentry, no device reports, no log uploads).
export function crashReportsOn(): boolean {
  return false;
}
