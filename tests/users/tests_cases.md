# Test Cases - POST /users (Add User)

## API Reference

| Item | Value |
|------|-------|
| **API** | Contact List API |
| **Base URL** | `https://thinking-tester-contact-list.herokuapp.com` |
| **Endpoint** | `POST /users` |
| **Description** | Creates a new user account |
| **Authentication** | None required |
| **Content-Type** | `application/json` |

### Request Body Schema

```json
{
  "firstName": "string (required)",
  "lastName":  "string (required)",
  "email":     "string (required, valid email, unique)",
  "password":  "string (required, min 7 characters)"
}
```

### Expected Responses

| Status Code | Meaning |
|-------------|---------|
| `201 Created` | User successfully created. Response contains user data + JWT token |
| `400 Bad Request` | Validation error (missing/invalid fields, password too short) |
| `401 Unauthorized` | (not applicable to this endpoint) |

### Tagging Strategy

Tags follow the **type-based** convention:
- `smoke` → Critical happy paths to validate quickly that the endpoint works
- `regression` → Full validation suite (all happy paths + negatives + edge cases)
- `happy_path` → Nominal scenarios (valid data, expected success)
- `negative_path` → Invalid inputs / errors expected
- `edge_case` → Boundary values, unusual inputs, and limit conditions

---

## 1. Happy Paths

### TC_ADD_USER_001 - Create user with all valid fields

**Tags:** `smoke` `happy_path` `regression`

**Description:** Verify a new user can be created with all valid required fields.

**Preconditions:**
- API is up and reachable
- The email used does not yet exist in the database

**Test Data:**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "john.doe1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON request body with valid data
2. Set header `Content-Type: application/json`
3. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created`
- Response body contains a `user` object with `_id`, `firstName`, `lastName`, `email`
- Response body contains a non-empty `token` (JWT)
- The `password` field is **not** returned in the response
- `firstName`, `lastName`, `email` in the response match the request

---

### TC_ADD_USER_002 - Create user with minimum valid password length (7 characters)

**Tags:** `happy_path` `regression` `edge_case`

**Description:** Verify the user is created when the password is exactly at the minimum allowed length (7 characters).

**Preconditions:**
- The email used does not yet exist in the database

**Test Data:**
```json
{
  "firstName": "Min",
  "lastName": "Pass",
  "email": "min.pass1710@invalid.invalid",
  "password": "Abc1234"
}
```

**Steps:**
1. Build the JSON body with a 7-character password
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created`
- A valid `token` is returned
- The `user._id` is a valid non-empty string

---

### TC_ADD_USER_003 - Create user with email containing valid special characters

**Tags:** `happy_path` `regression`

**Description:** Verify the API accepts emails with valid special characters allowed by RFC 5322 (`.`, `+`, `-`, `_`).

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Anna",
  "lastName": "Smith",
  "email": "anna.smith+qa_{{random}}@invalid-invalid.invalid.co",
  "password": "Password1"
}
```

**Steps:**
1. Build the JSON body with an email containing `+`, `.`, `-`, `_`
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created`
- The returned `user.email` matches exactly the email sent (case may be normalized to lowercase)

---

## 2. Negative Paths

### TC_ADD_USER_101 - Reject request when firstName is missing

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a creation request when the `firstName` field is missing.

**Preconditions:**
- None

**Test Data:**
```json
{
  "lastName": "Doe",
  "email": "no.firstname1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body **without** the `firstName` field
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message mentioning `firstName` (e.g., "Path `firstName` is required.")
- No `token` is returned
- No user is persisted in the database

---

### TC_ADD_USER_102 - Reject request when lastName is missing

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a creation request when the `lastName` field is missing.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "John",
  "email": "no.lastname1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body **without** the `lastName` field
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message mentioning `lastName`
- No user is created

---

### TC_ADD_USER_103 - Reject request when email is missing

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a creation request when the `email` field is missing.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body **without** the `email` field
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message mentioning `email`
- No user is created

---

### TC_ADD_USER_104 - Reject request when password is missing

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a creation request when the `password` field is missing.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "no.pwd1710@invalid.invalid"
}
```

**Steps:**
1. Build the JSON body **without** the `password` field
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message mentioning `password`
- No user is created

---

### TC_ADD_USER_105 - Reject email already in use (duplicate)

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects creation when the email is already registered.

**Preconditions:**
- A user with the email `duplicate@invalid.invalid` already exists (created in setup)

**Test Data:**
```json
{
  "firstName": "Dup",
  "lastName": "User",
  "email": "duplicate@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Create a first user with the email `duplicate@invalid.invalid` (setup phase)
2. Send a second `POST /users` with the **same email**

**Expected Result:**
- Status code: `400 Bad Request`
- Response body indicates the email is already in use (e.g., "Email address is already in use")
- The original user is not modified

---

### TC_ADD_USER_106 - Reject malformed email

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects an email that does not match a valid format.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Bad",
  "lastName": "Email",
  "email": "not-an-email",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body with an invalid email (no `@`, no domain)
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message mentioning email validation (e.g., "is not a valid email")
- No user is created

---

### TC_ADD_USER_107 - Reject password shorter than minimum (less than 7 characters)

**Tags:** `negative_path` `regression` `edge_case`

**Description:** Verify the API rejects a password under the minimum length of 7 characters.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Short",
  "lastName": "Pass",
  "email": "short.pass1710@invalid.invalid",
  "password": "Abc12"
}
```

**Steps:**
1. Build the JSON body with a 5-character password
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains an error message about the minimum password length
- No user is created

---

### TC_ADD_USER_108 - Reject empty JSON body

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a request with an empty body `{}`.

**Preconditions:**
- None

**Test Data:**
```json
{}
```

**Steps:**
1. Send `POST /users` with an empty JSON body
2. Set `Content-Type: application/json`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body lists all required missing fields
- No user is created

---

### TC_ADD_USER_109 - Reject invalid Content-Type

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a request that sends JSON-shaped data with an incorrect `Content-Type`.

**Preconditions:**
- None

**Test Data:** Same as TC_ADD_USER_001 but sent as `text/plain`.

**Steps:**
1. Build the JSON body with valid data
2. Set header `Content-Type: text/plain`
3. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request` (or `415 Unsupported Media Type` depending on implementation)
- No user is created

---

### TC_ADD_USER_110 - Reject malformed JSON body

**Tags:** `negative_path` `regression`

**Description:** Verify the API rejects a syntactically invalid JSON body.

**Preconditions:**
- None

**Test Data:** Raw payload (not valid JSON):
```
{ "firstName": "John", "lastName": "Doe", "email": "broken@invalid.invalid", "password": "MyPass123"
```
(missing closing brace)

**Steps:**
1. Send `POST /users` with the malformed payload
2. Set `Content-Type: application/json`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body indicates a JSON parsing error
- No user is created

---

## 3. Edge Cases

### TC_ADD_USER_201 - Do Not Accept very long firstName and lastName (max length)

**Tags:** `edge_case` `regression`

**Description:** Verify the API correctly handles names at a maximum reasonable length (e.g., 50 characters), or rejects them with a clear error if a limit exists.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
  "lastName":  "Bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb",
  "email": "long.name1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body with `firstName` and `lastName` at 50 characters each
2. Send `POST` request to `/users`

**Expected Result:**
- Either status `201 Created` and the names are stored as-is
- Or status `400 Bad Request` with a clear message about the length limit
- The behavior must be consistent and documented

---

### TC_ADD_USER_202 - Reject firstName exceeding max length

**Tags:** `edge_case` `negative_path` `regression`

**Description:** Verify the API rejects names exceeding the documented maximum length (e.g., > 50 characters).

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
  "lastName": "Doe",
  "email": "too.long1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body with a `firstName` of 100 characters
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains a message about the length limit
- No user is created

---

### TC_ADD_USER_203 - Reject empty string for required fields

**Tags:** `edge_case` `negative_path` `regression`

**Description:** Verify that empty strings (`""`) are not considered valid values for required fields.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "",
  "lastName": "",
  "email": "",
  "password": ""
}
```

**Steps:**
1. Build the JSON body with empty strings for all fields
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains validation errors for each empty field
- No user is created

---

### TC_ADD_USER_204 - Handle leading/trailing whitespace in fields

**Tags:** `edge_case` `regression`

**Description:** Verify how the API handles whitespace surrounding `firstName`, `lastName`, and `email`.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "  John  ",
  "lastName": "  Doe  ",
  "email": "  spaces1710@invalid.invalid  ",
  "password": "MyPass123"
}
```

**Steps:**
1. Build the JSON body with leading/trailing whitespace
2. Send `POST` request to `/users`

**Expected Result:**
- Either status `201 Created` with whitespace trimmed in the response
- Or status `400 Bad Request` if the API forbids such values
- The behavior must be consistent

---

### TC_ADD_USER_205 - Accept Unicode characters in name fields

**Tags:** `edge_case` `regression`

**Description:** Verify Unicode characters (accents, non-Latin scripts, emojis) are correctly handled in `firstName` and `lastName`.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Élodie",
  "lastName": "李",
  "email": "unicode1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Send the request with UTF-8 encoded fields
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created`
- The returned `firstName` and `lastName` match exactly the values sent (no encoding issues such as `Ã©` for `é`)

---

### TC_ADD_USER_206 - Email is case-insensitive (uniqueness check)

**Tags:** `edge_case` `negative_path` `regression`

**Description:** Verify two emails differing only in case (e.g., `User@invalid.invalid` vs `user@invalid.invalid`) are treated as the same email.

**Preconditions:**
- A user already exists with the email `case.test@invalid.invalid`

**Test Data:**
```json
{
  "firstName": "Case",
  "lastName": "Test",
  "email": "CASE.TEST@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Create a user with email `case.test@invalid.invalid` (setup)
2. Try to create a second user with email `CASE.TEST@invalid.invalid`

**Expected Result:**
- Status code: `400 Bad Request`
- Response indicates the email is already in use
- The behavior demonstrates the API treats emails case-insensitively

---

### TC_ADD_USER_207 - Reject SQL/NoSQL injection attempts in fields

**Tags:** `edge_case` `negative_path` `regression`

**Description:** Verify the API does not interpret special characters in input as commands (security check).

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "Robert'); DROP TABLE users;--",
  "lastName": "{ \"$gt\": \"\" }",
  "email": "injection1710@invalid.invalid",
  "password": "MyPass123"
}
```

**Steps:**
1. Send the JSON body containing the injection patterns
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created` and the strings are persisted as plain text
- **OR** Status code: `400 Bad Request` with a clear validation message
- The database and other users remain intact (no side effects)

---

### TC_ADD_USER_208 - Ignore unexpected/extra fields in body

**Tags:** `edge_case` `regression`

**Description:** Verify the API silently ignores additional fields not part of the schema.

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": "John",
  "lastName": "Doe",
  "email": "extra1710@invalid.invalid",
  "password": "MyPass123",
  "isAdmin": true,
  "role": "superadmin",
  "balance": 9999999
}
```

**Steps:**
1. Build the JSON body with extra fields (`isAdmin`, `role`, `balance`)
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `201 Created`
- The response body does **not** contain the extra fields
- The created user does not have elevated privileges (security: mass assignment must be prevented)

---

### TC_ADD_USER_209 - Reject incorrect data types

**Tags:** `edge_case` `negative_path` `regression`

**Description:** Verify the API rejects fields with the wrong data type (e.g., a number instead of a string).

**Preconditions:**
- None

**Test Data:**
```json
{
  "firstName": 12345,
  "lastName": true,
  "email": ["array@invalid.invalid"],
  "password": null
}
```

**Steps:**
1. Build the JSON body with wrong types for each field
2. Send `POST` request to `/users`

**Expected Result:**
- Status code: `400 Bad Request`
- Response body contains validation messages indicating type errors
- No user is created

---

## Summary

| Category | Number of test cases |
|----------|----------------------|
| Happy Paths | 3 |
| Negative Paths | 10 |
| Edge Cases | 9 |
| **Total** | **22** |

### Recommended execution order

1. **Smoke** (`smoke` tag) → 1 test (TC_ADD_USER_001) — quick health check
2. **Happy Paths** (`happy_path` tag) → 3 tests
3. **Negative Paths** (`negative_path` tag) → 10 tests
4. **Edge Cases** (`edge_case` tag) → 9 tests

### Robot Framework execution examples

```bash
# Run only the smoke tests
robot --include smoke tests/

# Run the full regression suite
robot --include regression tests/

# Run only the negative paths
robot --include negative_path tests/

# Exclude edge cases (faster CI run)
robot --exclude edge_case tests/
```

---

## Tips for Robot Framework implementation

- Use the **`RequestsLibrary`** to call the HTTP endpoints
- Use **`Collections`** to validate JSON response bodies
- Use **`String`** to generate random emails (`Generate Random String`)
- Centralize the `base_url` and tokens in a `Variables` section or `.resource` file
- Implement a `Setup` / `Teardown` to clean up created users when possible
- Validate **status codes**, **headers**, and **body content** in every test
- Prefer **structural assertions** (key presence, type) over **exact value assertions** for fields like `_id` or `token`