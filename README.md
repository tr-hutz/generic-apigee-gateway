# Generic Apigee Gateway

A production-grade API gateway for SugarCRM built on Apigee with:

* Config-driven routing
* OAuth2 token management (access + refresh token)
* Automatic token refresh
* Transparent retry-once on 401
* Centralized security
* Request/response transformation
* Caching support

---

## 🧠 Architecture Overview

```
Client
  ↓
Apigee (/sugar/*)
  ↓
[Config Loader]
[Security Engine]
[OAuth Manager]
[Routing Engine]
[Transformation Layer]
  ↓
SugarCRM REST API
```

---

## 📦 Project Structure

```
apiproxy/
├── generic-apigee-gateway.xml
├── proxies/
│   └── default.xml
├── targets/
│   └── default.xml
├── policies/
│   ├── AM-InjectToken.xml
│   ├── AM-RetryFlag.xml
│   ├── AM-SetRetry.xml
│   ├── JS-TokenManager.xml
│   ├── KVM-LoadSecrets.xml
│   ├── LC-GetToken.xml
│   ├── LC-PutToken.xml
│   ├── SC-GetOAuthToken.xml
│   ├── SC-RefreshToken.xml
│   └── RC-InvalidateToken.xml
└── resources/
    └── jsc/
        └── JS-TokenManager.js
```

---

## 🔐 OAuth Flow

### Token Lifecycle

1. Try cached `access_token`
2. If missing → use `refresh_token`
3. If refresh fails → fallback to password grant
4. Store tokens in cache
5. Inject into request

---

### Retry-on-401

If backend returns `401 Unauthorized`:

1. Invalidate cached token
2. Refresh token
3. Retry request **once**
4. Return response to client

👉 Fully transparent to client

---

## ⚙️ Configuration (KVM)

### 1. Create Encrypted KVM

Name: `sugarcrm-secrets`
Scope: `environment`
Encrypted: ✅ YES

### Required Keys

| Key           | Description         |
| ------------- | ------------------- |
| client_id     | OAuth client ID     |
| client_secret | OAuth client secret |
| username      | SugarCRM username   |
| password      | SugarCRM password   |

---

## 🚀 Deployment

### 1. Zip Bundle

```
zip -r sugarcrm-gateway.zip apiproxy/
```

### 2. Deploy

Using Apigee CLI:

```
apigeecli apis import -f sugarcrm-gateway.zip
apigeecli apis deploy --name sugarcrm-gateway --env test
```

---

## 🌐 Usage

### Example Request

```
GET /sugar/customers
x-api-key: YOUR_API_KEY
```

---

## 🔄 Token Strategy

| Token Type    | Storage | TTL                   |
| ------------- | ------- | --------------------- |
| access_token  | Cache   | expires_in - buffer   |
| refresh_token | Cache   | long-lived (~30 days) |

---

## ⚠️ Important Notes

### Security

* Never expose:

  * client_secret
  * refresh_token
* Use encrypted KVM only
* Do not log sensitive values

---

### Retry Behavior

* Retry happens **only once**
* Prevents infinite loops
* Recommended for:

  * GET requests (safe)
  * POST requires idempotency handling

---

### Performance

* Access tokens cached → fast path
* Refresh only when needed
* Reduces load on SugarCRM auth endpoint

---

## 🧪 Testing Scenarios

| Scenario         | Expected Behavior |
| ---------------- | ----------------- |
| Valid token      | Request succeeds  |
| Expired token    | Auto refresh      |
| Invalid token    | Retry once        |
| No refresh token | Password fallback |

---

## 🔧 Customization

You can extend this gateway to support:

* Config-driven routing (KVM JSON)
* Field mapping / transformation
* Multi-tenant tokens
* Rate limiting per API
* Composite APIs

---

## 🚀 Future Improvements

* Distributed locking (avoid token race)
* External secret manager (Vault)
* Circuit breaker for SugarCRM
* Monitoring & alerting
* GraphQL gateway layer

---

## 🧭 Summary

This gateway provides:

* Secure OAuth handling
* Zero client-side auth logic
* Resilient retry mechanism
* Scalable API architecture

---

## 📞 Support

For enhancements or architecture upgrades, extend:

* Token strategy
* Config-driven routing
* Multi-tenant support

---
