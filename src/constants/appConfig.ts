/**
 * Application-level configuration.
 * Modify these values before building for self-hosted or development builds.
 */
export const appConfig = {
  /**
   * When true, Pro features require a paid membership (default production behavior).
   * When false, all Pro features are available without membership verification.
   */
  isEnablePaidMembership: false,
};

export function isPaidMembershipEnabled(): boolean {
  return appConfig.isEnablePaidMembership;
}

export function hasProAccess(isAuthed: boolean | string): boolean {
  if (!isPaidMembershipEnabled()) {
    return true;
  }
  return isAuthed === true || isAuthed === "yes";
}
