import AsyncStorage from '@react-native-async-storage/async-storage';
import { createClient } from '@supabase/supabase-js';
import { Platform } from 'react-native';

// Personal build: no ZYX server. The client is kept so the screens that use it still load, but nothing leaves the phone:
// every request is answered here with an error (400: the library does not retry it), and live channels never connect.
const offlineFetch = (async () =>
  new Response(JSON.stringify({ code: 'offline', message: 'Network request failed (no server in this build)' }), {
    status: 400,
    headers: { 'Content-Type': 'application/json' },
  })) as typeof fetch;

export const supabase = createClient('https://disabled.invalid', 'disabled', {
  global: { fetch: offlineFetch },
  auth: {
    storage: Platform.OS === 'web' ? undefined : AsyncStorage,
    autoRefreshToken: false,
    persistSession: true,
    detectSessionInUrl: false,
    flowType: 'pkce',
  },
});
supabase.realtime.connect = () => {};
