// Static config lives in app.json. This wrapper only injects the GitHub Pages
// base path (set by CI as EXPO_BASE_URL=/<repo>) so the web export works from a sub-path.
module.exports = ({ config }) => ({
  ...config,
  experiments: { ...(config.experiments ?? {}), baseUrl: process.env.EXPO_BASE_URL ?? '' },
});
