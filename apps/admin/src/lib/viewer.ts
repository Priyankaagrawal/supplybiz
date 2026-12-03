import 'server-only';
import { cache } from 'react';
import { api } from './api';
// One request-scoped identity read for shell and workspace; never a cross-session cache.
export const adminViewer = cache(async (token: string) =>
 (await api(token).GET('/api/v1/admin/auth/me')).data);
