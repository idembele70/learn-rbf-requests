# Test Cases: GET /users/me

**Endpoint:** `GET https://thinking-tester-contact-list.herokuapp.com/users/me`
**Description:** Retrieve the profile of the currently authenticated user.

---

## 🟢 Happy Path

### TC-H-01 | Retrieve profile with a valid token
**Tags:** `happy` `users` `smoke`
**Documentation:** Verify that an authenticated user can successfully retrieve their own profile data.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `john.doe.1710@invalid.invalid` and password `Password1710!` | User is created and a token is returned |
| 2 | Send `GET /users/me` with header `Authorization: Bearer {token}` | Status code `200 OK` |
| 3 | Validate response body | Body contains `_id`, `firstName`, `lastName`, `email` matching the created user |
| 4 | Delete the created user | Cleanup confirmed |

---

### TC-H-02 | Response returns the correct email
**Tags:** `happy` `data-integrity`
**Documentation:** Verify that the email returned in the response matches the email used at user creation.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `jane.smith.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Send `GET /users/me` with the valid token | Status code `200 OK` |
| 3 | Validate the `email` field in the response | Equals `jane.smith.1710@invalid.invalid` |
| 4 | Delete the created user | Cleanup confirmed |

---

### TC-H-03 | Response Content-Type is JSON
**Tags:** `happy` `contract`
**Documentation:** Verify that the response Content-Type header is `application/json`.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `mark.test.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Send `GET /users/me` with the valid token | Status code `200 OK` |
| 3 | Validate the `Content-Type` response header | Equals `application/json; charset=utf-8` |
| 4 | Delete the created user | Cleanup confirmed |

---

## 🔴 Negative

### TC-N-01 | Request without Authorization header
**Tags:** `negative` `users`
**Documentation:** Verify that the endpoint rejects requests sent without an Authorization header.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Send `GET /users/me` without any Authorization header | Status code `401 Unauthorized` |

---

### TC-N-02 | Request with an invalid token
**Tags:** `negative` `users`
**Documentation:** Verify that the endpoint rejects requests sent with a malformed or invalid token.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Send `GET /users/me` with header `Authorization: Bearer invalid_token_1710` | Status code `401 Unauthorized` |

---

### TC-N-03 | Request with a revoked token after logout
**Tags:** `negative` `users` `session`
**Documentation:** Verify that a token can no longer be used after the user has logged out.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `logout.user.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Call `POST /users/logout` with the valid token | Status code `200 OK` |
| 3 | Send `GET /users/me` with the same (now revoked) token | Status code `401 Unauthorized` |
| 4 | Re-login and delete the user | Cleanup confirmed |

---

## 🟡 Edge

### TC-E-01 | Authorization header without "Bearer" prefix
**Tags:** `edge` `users` `format`
**Documentation:** Verify how the API handles a token sent without the `Bearer` keyword.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `edge.bearer.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Send `GET /users/me` with header `Authorization: {token}` (no "Bearer ") | Status code `200 OK` |
| 3 | Delete the created user | Cleanup confirmed |

---

### TC-E-02 | Wrong HTTP method on /users/me
**Tags:** `edge` `method`
**Documentation:** Verify that an unsupported HTTP method on `/users/me` does not return user data.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `edge.method.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Send `POST /users/me` with the valid token | Status code `404 Not Found` or `405 Method Not Allowed` |
| 3 | Delete the created user | Cleanup confirmed |

---

### TC-E-03 | Request with a deleted user's token
**Tags:** `edge` `users` `lifecycle`
**Documentation:** Verify that a token tied to a deleted user account is no longer accepted.

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Create a user with email `deleted.user.1710@invalid.invalid` | User is created and a token is returned |
| 2 | Call `DELETE /users/me` with the valid token | Status code `200 OK` |
| 3 | Send `GET /users/me` with the same token | Status code `401 Unauthorized` |