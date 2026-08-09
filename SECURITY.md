# Security Policy

## Reporting Vulnerabilities

**Do NOT create public issues for security vulnerabilities.**

Instead, email: security@prisma.local

Please include:
- Description of vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

## Security Best Practices

### Frontend (Browser)

✅ **API Key Storage**
- Keys stored in browser `localStorage` only
- Never logged or exposed in console
- Cleared when browser cache is cleared
- Use browser's DevTools to verify

✅ **Data Transmission**
- Always use HTTPS in production
- WebSocket connections use WSS
- CORS headers restrict origin access

✅ **Input Validation**
- All inputs validated client-side
- Request payloads sanitized
- XSS prevention through React escaping

### Backend (Server)

✅ **API Key Handling**
- Keys accepted only in headers
- Never logged or persisted
- Not stored in database
- Passed directly to external APIs

✅ **Request Validation**
- Pydantic models validate all inputs
- Type checking enforced
- Size limits on uploads
- Rate limiting on endpoints

✅ **Authentication**
- CORS configured for approved origins
- Health endpoints publicly accessible
- Research endpoints require API keys
- No authentication bypass methods

## Known Limitations

⚠️ **Browser Storage**
- `localStorage` is accessible to all JavaScript
- Only use BYOK keys in trusted environments
- Don't use on shared computers

⚠️ **WebSocket**
- Plain HTTP WebSocket vulnerable to MITM
- Use WSS (WebSocket Secure) in production
- Verify server certificate validity

⚠️ **API Rate Limits**
- Literature APIs have rate limits
- Respect service ToS
- Implement backoff strategies

## Security Updates

- Subscribe to releases for security patches
- Update dependencies regularly
- Monitor GitHub Dependabot alerts

## Compliance

- GDPR: No personal data stored on server
- HIPAA: Not compliant (don't store PHI)
- FERPA: Not compliant (don't store educational records)
- SOC 2: Not SOC 2 compliant

## Audit Logging

Enable logging for audit trails:

```env
LOG_LEVEL=debug
ENVIRONMENT=production
```

Logs stored in `/app/logs/` directory.

---

Last updated: 2024-01-01
