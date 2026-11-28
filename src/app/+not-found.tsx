import { Redirect } from 'expo-router';
// Unknown paths (e.g. when the web build is hosted under another path) start the app from the beginning.
export default function NotFound() {
  return <Redirect href="/onboarding/welcome" />;
}
