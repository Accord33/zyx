// The language YouTube Music answers in: Japanese when the app is in Japanese (米津玄師 instead of Kenshi Yonezu),
// else its default (English), as before. Set by ThemeProvider, read by music/ytmusic.ts.
let lang: 'ja' | undefined;
export const setContentLang = (l: string) => {
  lang = l === 'ja' ? 'ja' : undefined;
};
export const contentLang = () => lang;
// Cache keys: answers in Japanese are kept apart from the others
export const langKey = (k: string) => (lang ? `${k}:${lang}` : k);
