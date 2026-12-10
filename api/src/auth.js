import { createHmac, timingSafeEqual } from 'node:crypto';

const tokenLifetimeSeconds = 60 * 60 * 24 * 7;

function jwtSecret() {
  const secret = process.env.JWT_SECRET;
  if (!secret || secret.length < 32) {
    throw new Error('JWT_SECRET must contain at least 32 characters.');
  }
  return secret;
}

export function validateAuthConfig() {
  jwtSecret();
}

function signature(input) {
  return createHmac('sha256', jwtSecret())
    .update(input)
    .digest('base64url');
}

export function createAccessToken(userId) {
  const now = Math.floor(Date.now() / 1000);
  const header = Buffer.from(
    JSON.stringify({ alg: 'HS256', typ: 'JWT' }),
  ).toString('base64url');
  const payload = Buffer.from(
    JSON.stringify({ sub: userId, iat: now, exp: now + tokenLifetimeSeconds }),
  ).toString('base64url');
  const input = `${header}.${payload}`;
  return `${input}.${signature(input)}`;
}

export function requireAuth(req, res, next) {
  const [scheme, token] = (req.get('authorization') ?? '').split(' ');
  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ error: 'Please sign in to continue.' });
  }

  try {
    const parts = token.split('.');
    if (parts.length !== 3) throw new Error('Invalid token.');

    const input = `${parts[0]}.${parts[1]}`;
    const expected = Buffer.from(signature(input));
    const received = Buffer.from(parts[2]);
    if (
      expected.length !== received.length ||
      !timingSafeEqual(expected, received)
    ) {
      throw new Error('Invalid token.');
    }

    const header = JSON.parse(
      Buffer.from(parts[0], 'base64url').toString('utf8'),
    );
    const payload = JSON.parse(
      Buffer.from(parts[1], 'base64url').toString('utf8'),
    );
    if (
      header.alg !== 'HS256' ||
      typeof payload.sub !== 'string' ||
      payload.exp <= Math.floor(Date.now() / 1000)
    ) {
      throw new Error('Expired token.');
    }

    req.auth = { userId: payload.sub };
    return next();
  } catch {
    return res.status(401).json({ error: 'Your session expired. Please sign in again.' });
  }
}

export function optionalAuth(req, _res, next) {
  const [scheme, token] = (req.get('authorization') ?? '').split(' ');
  if (scheme !== 'Bearer' || !token) return next();

  try {
    const parts = token.split('.');
    if (parts.length !== 3) return next();
    const input = `${parts[0]}.${parts[1]}`;
    const expected = Buffer.from(signature(input));
    const received = Buffer.from(parts[2]);
    if (
      expected.length !== received.length ||
      !timingSafeEqual(expected, received)
    ) return next();
    const header = JSON.parse(
      Buffer.from(parts[0], 'base64url').toString('utf8'),
    );
    const payload = JSON.parse(
      Buffer.from(parts[1], 'base64url').toString('utf8'),
    );
    if (
      header.alg === 'HS256' &&
      typeof payload.sub === 'string' &&
      payload.exp > Math.floor(Date.now() / 1000)
    ) {
      req.auth = { userId: payload.sub };
    }
  } catch {
    // Public requests remain available when an optional token is invalid.
  }
  return next();
}

export function requireSelf(req, res, next) {
  if (req.params.id !== req.auth.userId) {
    return res.status(403).json({ error: 'You cannot access this account.' });
  }
  return next();
}
