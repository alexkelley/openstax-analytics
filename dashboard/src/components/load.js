// Volume labels shared by every page.
export const volumeName = (v) => `Vol ${v}`;
export const slugToVolume = (slug) => Number(String(slug).slice(-1));
