import { config } from '../config';
import type { UserRecord, LawyerRecord } from '../models/db';

const PROJECT_ID = config.firebase?.projectId || 'lawyer-cfee5';
const API_KEY = config.firebase?.apiKey || '';
const BASE_DOC_URL = `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents`;

function toFirestoreValue(val: any): any {
  if (val === null || val === undefined) return { nullValue: null };
  if (typeof val === 'boolean') return { booleanValue: val };
  if (typeof val === 'number') {
    return Number.isInteger(val) ? { integerValue: String(val) } : { doubleValue: val };
  }
  if (typeof val === 'string') return { stringValue: val };
  if (Array.isArray(val)) {
    return { arrayValue: { values: val.map((item) => toFirestoreValue(item)) } };
  }
  if (typeof val === 'object') {
    const fields: Record<string, any> = {};
    for (const [k, v] of Object.entries(val)) {
      if (v !== undefined) {
        fields[k] = toFirestoreValue(v);
      }
    }
    return { mapValue: { fields } };
  }
  return { stringValue: String(val) };
}

function fromFirestoreValue(v: any): any {
  if (!v || typeof v !== 'object') return undefined;
  if ('nullValue' in v) return null;
  if ('booleanValue' in v) return Boolean(v.booleanValue);
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return Number(v.doubleValue);
  if ('stringValue' in v) return String(v.stringValue);
  if ('arrayValue' in v) {
    return (v.arrayValue?.values || []).map((item: any) => fromFirestoreValue(item));
  }
  if ('mapValue' in v) {
    const out: Record<string, any> = {};
    const fields = v.mapValue?.fields || {};
    for (const [k, val] of Object.entries(fields)) {
      out[k] = fromFirestoreValue(val);
    }
    return out;
  }
  return undefined;
}

function docToObject(doc: any): Record<string, any> | null {
  if (!doc || !doc.fields) return null;
  const out: Record<string, any> = {};
  for (const [k, v] of Object.entries(doc.fields)) {
    out[k] = fromFirestoreValue(v);
  }
  return out;
}

export class FirestoreSyncService {
  /**
   * Single unified table (`users` collection) storing both Client and Lawyer details.
   * When `lawyerProfile` is provided, it is embedded directly inside the user document.
   */
  static async upsertUser(user: UserRecord, lawyerProfile?: LawyerRecord | null): Promise<void> {
    if (!API_KEY) return;
    try {
      const payload: Record<string, any> = {
        id: user.id,
        email: user.email.toLowerCase(),
        password: user.password,
        firstName: user.firstName,
        lastName: user.lastName,
        fullName: `${user.firstName} ${user.lastName}`.trim(),
        role: user.role,
        phone: user.phone,
        googleId: user.googleId,
        profilePicture: user.profilePicture,
        isActive: user.isActive,
        isEmailVerified: user.isEmailVerified,
        createdAt: user.createdAt,
        updatedAt: new Date().toISOString(),
      };
      if (lawyerProfile) {
        payload.lawyerProfile = lawyerProfile;
      }

      const fields: Record<string, any> = {};
      for (const [k, v] of Object.entries(payload)) {
        if (v !== undefined) {
          fields[k] = toFirestoreValue(v);
        }
      }

      const docId = encodeURIComponent(user.id);
      const resp = await fetch(`${BASE_DOC_URL}/users/${docId}?key=${encodeURIComponent(API_KEY)}`, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ fields }),
      });
      if (!resp.ok) {
        const errText = await resp.text();
        console.warn(`[FirestoreSync] upsertUser failed (${resp.status}):`, errText.slice(0, 180));
      }
    } catch (err: any) {
      console.warn('[FirestoreSync] upsertUser error:', err.message);
    }
  }

  static async findUserByEmail(
    email: string
  ): Promise<{ user: UserRecord; lawyerProfile?: LawyerRecord | null } | null> {
    if (!API_KEY) return null;
    try {
      const cleanEmail = email.trim().toLowerCase();
      const resp = await fetch(`${BASE_DOC_URL}:runQuery?key=${encodeURIComponent(API_KEY)}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          structuredQuery: {
            from: [{ collectionId: 'users' }],
            where: {
              fieldFilter: {
                field: { fieldPath: 'email' },
                op: 'EQUAL',
                value: { stringValue: cleanEmail },
              },
            },
            limit: 1,
          },
        }),
      });
      if (!resp.ok) return null;
      const rows: any = await resp.json();
      if (!Array.isArray(rows) || rows.length === 0 || !rows[0].document) return null;
      const obj = docToObject(rows[0].document);
      if (!obj || !obj.email) return null;

      const user: UserRecord = {
        id: obj.id || `usr_${Date.now()}`,
        email: String(obj.email).toLowerCase(),
        password: obj.password || undefined,
        firstName: obj.firstName || 'User',
        lastName: obj.lastName || 'Member',
        role: (obj.role as any) || 'CLIENT',
        phone: obj.phone || undefined,
        googleId: obj.googleId || undefined,
        profilePicture: obj.profilePicture || undefined,
        isActive: obj.isActive !== undefined ? Boolean(obj.isActive) : true,
        isEmailVerified: obj.isEmailVerified !== undefined ? Boolean(obj.isEmailVerified) : true,
        createdAt: obj.createdAt || new Date().toISOString(),
      };
      const lawyerProfile = (obj.lawyerProfile as LawyerRecord | undefined) || null;
      return { user, lawyerProfile };
    } catch (err: any) {
      console.warn('[FirestoreSync] findUserByEmail error:', err.message);
      return null;
    }
  }

  static async listAllUsers(): Promise<Array<{ user: UserRecord; lawyerProfile?: LawyerRecord | null }>> {
    if (!API_KEY) return [];
    const results: Array<{ user: UserRecord; lawyerProfile?: LawyerRecord | null }> = [];
    try {
      let pageToken: string | undefined = undefined;
      for (let page = 0; page < 10; page++) {
        const qs = new URLSearchParams({ pageSize: '200', key: API_KEY });
        if (pageToken) qs.set('pageToken', pageToken);
        const resp = await fetch(`${BASE_DOC_URL}/users?${qs.toString()}`, { method: 'GET' });
        if (!resp.ok) break;
        const json: any = await resp.json();
        const docs = Array.isArray(json.documents) ? json.documents : [];
        for (const doc of docs) {
          const obj = docToObject(doc);
          if (!obj || !obj.email) continue;
          const user: UserRecord = {
            id: obj.id || String(doc.name || '').split('/').pop() || `usr_${Date.now()}`,
            email: String(obj.email).toLowerCase(),
            password: obj.password || undefined,
            firstName: obj.firstName || 'User',
            lastName: obj.lastName || 'Member',
            role: (obj.role as any) || 'CLIENT',
            phone: obj.phone || undefined,
            googleId: obj.googleId || undefined,
            profilePicture: obj.profilePicture || undefined,
            isActive: obj.isActive !== undefined ? Boolean(obj.isActive) : true,
            isEmailVerified: obj.isEmailVerified !== undefined ? Boolean(obj.isEmailVerified) : true,
            createdAt: obj.createdAt || new Date().toISOString(),
          };
          const lawyerProfile = (obj.lawyerProfile as LawyerRecord | undefined) || null;
          results.push({ user, lawyerProfile });
        }
        if (!json.nextPageToken) break;
        pageToken = json.nextPageToken;
      }
    } catch (err: any) {
      console.warn('[FirestoreSync] listAllUsers error:', err.message);
    }
    return results;
  }
}
