// Personal build: Sentry's native SDK is left out of the app (its JavaScript is replaced in metro.config.js)
module.exports = { dependencies: { '@sentry/react-native': { platforms: { ios: null, android: null } } } };
