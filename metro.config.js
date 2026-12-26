// Expo's default Metro config. Personal build: every import of Sentry gets an empty stand-in, so none of it is bundled
const path = require('path');
const { getDefaultConfig } = require('expo/metro-config');

const config = getDefaultConfig(__dirname);
config.resolver.resolveRequest = (context, name, platform) =>
  name === '@sentry/react-native' || name.startsWith('@sentry/react-native/')
    ? { type: 'sourceFile', filePath: path.join(__dirname, 'src/sentryStub.ts') }
    : context.resolveRequest(context, name, platform);

module.exports = config;
