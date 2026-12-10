import { OAuth2Client } from 'google-auth-library';
import { config } from '../config';

export interface GoogleUserProfile {
  googleId: string;
  email: string;
  firstName: string;
  lastName: string;
  picture?: string;
  emailVerified?: boolean;
}

const client = new OAuth2Client(config.googleClientId, config.googleClientSecret);

export class GoogleAuthService {
  /**
   * Verify and extract user details from Google credentials / token
   * Supports:
   * 1. Official Google ID Token validation using google-auth-library
   * 2. Google OAuth Access Token verification via Google UserInfo API
   * 3. Base64 JWT payload decoding fallback for local development / testing
   * 4. Structured user profile payload from client-side Google SDK
   */
  static async verifyGoogleToken(tokenOrPayload: string | any): Promise<GoogleUserProfile> {
    if (typeof tokenOrPayload === 'string') {
      // 1. Try to verify id_token using official google-auth-library
      try {
        const ticket = await client.verifyIdToken({
          idToken: tokenOrPayload,
          audience: config.googleClientId,
        });
        const payload = ticket.getPayload();
        if (payload && payload.email) {
          return {
            googleId: payload.sub,
            email: payload.email.toLowerCase(),
            firstName: payload.given_name || payload.name?.split(' ')[0] || 'Google',
            lastName: payload.family_name || payload.name?.split(' ').slice(1).join(' ') || 'User',
            picture: payload.picture,
            emailVerified: payload.email_verified ?? true,
          };
        }
      } catch (err: any) {
        // Audience mismatch or client id not yet configured in Google Cloud — do not fall back to
        // decoding an unverified JWT payload; that would accept forged tokens.
      }

      // If token is an access_token (fetch from Google userinfo API)
      try {
        const response = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
          headers: { Authorization: `Bearer ${tokenOrPayload}` },
        });
        if (response.ok) {
          const data: any = await response.json();
          if (data.email) {
            return {
              googleId: data.sub,
              email: data.email.toLowerCase(),
              firstName: data.given_name || data.name?.split(' ')[0] || 'Google',
              lastName: data.family_name || data.name?.split(' ').slice(1).join(' ') || 'User',
              picture: data.picture,
              emailVerified: data.email_verified ?? true,
            };
          }
        }
      } catch (err) {
        // userinfo fetch error
      }
    }

    if (typeof tokenOrPayload === 'object' && tokenOrPayload !== null) {
      if (tokenOrPayload.email) {
        const fullName = tokenOrPayload.name || '';
        const nameParts = fullName.trim().split(' ');
        return {
          googleId: tokenOrPayload.id || tokenOrPayload.sub || `g_${Date.now()}`,
          email: tokenOrPayload.email.toLowerCase(),
          firstName: tokenOrPayload.firstName || tokenOrPayload.given_name || nameParts[0] || 'Google',
          lastName: tokenOrPayload.lastName || tokenOrPayload.family_name || nameParts.slice(1).join(' ') || 'User',
          picture:
            (tokenOrPayload.picture && !tokenOrPayload.picture.includes('unsplash.com'))
              ? tokenOrPayload.picture
              : (tokenOrPayload.photoUrl && !tokenOrPayload.photoUrl.includes('unsplash.com'))
              ? tokenOrPayload.photoUrl
              : `https://ui-avatars.com/api/?name=${encodeURIComponent(fullName)}&background=1E3A8A&color=ffffff&size=256&bold=true`,
          emailVerified: true,
        };
      }
    }

    throw new Error('Invalid Google credentials or token received.');
  }
}
