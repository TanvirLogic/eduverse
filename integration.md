# API Integration Guide — Universal

> A copy-paste workflow for integrating any backend API with any frontend, using AI as your coding partner. No backend experience required.

---

## How This Works (3 Minutes)

1. **Copy the prompt template** below, fill in your API specs
2. **Paste to AI** (ChatGPT, Claude, etc.)
3. **AI returns ready-to-use code** with file paths — just copy into your project

That's it. The template works for any stack: Flutter, React, Next.js, SwiftUI, etc.

---

## The Universal Prompt Template

```markdown
You are integrating a backend API into a frontend project.

## Project Info
- Stack: {e.g. Flutter + Provider, React + Axios, Next.js + fetch, SwiftUI + URLSession}
- State management: {e.g. ChangeNotifier, useState, Redux, none}
- HTTP client/library: {e.g. http package, Axios, fetch, URLSession}
- Base URL: {backend base URL}
- Auth method: {Bearer token / API key / none / cookie-based}
- Auth header format: {e.g. "Authorization: Bearer $token"}

## API Spec

Feature name: {e.g. products, users, orders}
Endpoint: {method} {path}
Example: GET /api/products

Request body (if any):
```json
{ "field": "value" }
```

Response:
```json
{ "success": true, "data": { ... }  or  [ ... ] }
```

## Required Output

For each file, start with a comment showing the full file path.
Generate all layers needed following the project's existing patterns:

1. **Data layer** — API call function / class (HTTP request, parse response, error handling)
2. **Business/Auth layer** — If the project uses use cases / services / hooks
3. **State/UI layer** — Provider / hook / state that the UI consumes
4. **Component/Page** — The UI widget/component that displays the data
5. **Integration** — Any registration, routing, or wiring needed (DI, app entry point)

Make each file complete — no placeholders, no "TODO".
```

---

## Common Code Templates

When the AI responds, it will follow patterns like these. You can also copy-paste these directly for simple cases.

### 1. Simple GET (any stack)

**Flutter:**
```dart
Future<List<Product>> getProducts() async {
  final response = await http.get(
    Uri.parse('$baseUrl/products'),
    headers: {'Authorization': 'Bearer $token'},
  );
  if (response.statusCode != 200) throw Exception('Failed to load');
  final List<dynamic> data = jsonDecode(response.body)['data'];
  return data.map((e) => Product.fromJson(e)).toList();
}
```

**React (Axios):**
```js
const getProducts = async () => {
  const { data } = await axios.get('/api/products');
  return data.data;  // your API envelope
};
```

**Next.js (fetch):**
```ts
const getProducts = async (): Promise<Product[]> => {
  const res = await fetch('/api/products');
  const json = await res.json();
  return json.data;
};
```

### 2. POST with body

**Flutter:**
```dart
Future<Product> createProduct(Product product) async {
  final response = await http.post(
    Uri.parse('$baseUrl/products'),
    headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
    body: jsonEncode(product.toJson()),
  );
  if (response.statusCode != 201) throw Exception('Failed to create');
  return Product.fromJson(jsonDecode(response.body)['data']);
}
```

**React (Axios):**
```js
const createProduct = async (product) => {
  const { data } = await axios.post('/api/products', product);
  return data.data;
};
```

### 3. Error handling wrapper

Every API call should be wrapped so the UI always gets clean errors:

**Flutter:**
```dart
Future<T> safeApiCall<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on SocketException {
    throw AppError('No internet connection');
  } on TimeoutException {
    throw AppError('Server is slow, try again');
  } on HttpException catch (e) {
    throw AppError('Server error: ${e.message}');
  } catch (e) {
    throw AppError('Something went wrong');
  }
}
```

**React:**
```js
const safeApiCall = async (call) => {
  try {
    return await call();
  } catch (err) {
    if (err.code === 'ERR_NETWORK') throw new Error('No internet connection');
    if (err.code === 'ECONNABORTED') throw new Error('Request timed out');
    throw new Error(err.response?.data?.message || 'Something went wrong');
  }
};
```

### 4. Paginated list (infinite scroll)

**Data layer:**
```dart
Future<PaginatedResult<Product>> getProducts(int page, {int limit = 20}) async {
  final response = await http.get(Uri.parse('$baseUrl/products?page=$page&limit=$limit'));
  final body = jsonDecode(response.body)['data'];
  return PaginatedResult(
    items: (body['items'] as List).map((e) => Product.fromJson(e)).toList(),
    hasMore: body['page'] < body['totalPages'],
    page: body['page'],
    totalPages: body['totalPages'],
  );
}
```

**State (any stack):**
```
isLoading = false
isLoadingMore = false
items = []
hasMore = true
page = 1

loadMore():
  if isLoadingMore or !hasMore → return
  isLoadingMore = true
  data = await getProducts(page)
  items += data.items
  hasMore = data.hasMore
  page++
  isLoadingMore = false
```

### 5. File upload

**Flutter (multipart):**
```dart
Future<String> uploadFile(File file) async {
  final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'));
  request.headers['Authorization'] = 'Bearer $token';
  request.files.add(await http.MultipartFile.fromPath('file', file.path));
  final response = await request.send();
  final body = await response.stream.bytesToString();
  return jsonDecode(body)['data']['url'];
}
```

**React:**
```js
const uploadFile = async (file) => {
  const formData = new FormData();
  formData.append('file', file);
  const { data } = await axios.post('/api/upload', formData);
  return data.data.url;
};
```

### 6. Auth (login + token storage)

**Flutter:**
```dart
Future<void> login(String email, String password) async {
  final response = await http.post(
    Uri.parse('$baseUrl/auth/login'),
    body: {'email': email, 'password': password},
  );
  final body = jsonDecode(response.body);
  if (!body['success']) throw Exception(body['message']);
  final token = body['data']['accessToken'];
  await storage.write('token', token);  // save for future requests
}
```

**React:**
```js
const login = async (email, password) => {
  const { data } = await axios.post('/api/auth/login', { email, password });
  localStorage.setItem('token', data.data.accessToken);
  axios.defaults.headers.common['Authorization'] = `Bearer ${data.data.accessToken}`;
};
```

---

## API Response Patterns (Most Backends Use One Of These)

When the AI asks "what does the response look like?" — pick the one that matches:

| Pattern | Example | How to read it |
|---------|---------|----------------|
| **Wrapped single** | `{ success: true, data: { id: 1, name: "X" } }` | `response.data.data` or `response['data']` |
| **Wrapped list** | `{ success: true, data: [ { id: 1 }, { id: 2 } ] }` | `response.data.data[0]` — but most backends return `{ data: [...] }` not `{ data: { data: [...] } }` |
| **Direct object** | `{ id: 1, name: "X" }` | Just `response` directly |
| **Direct array** | `[ { id: 1 }, { id: 2 } ]` | `response[0]` |
| **Paginated** | `{ success: true, data: { items: [...], total: 50, page: 1, totalPages: 5 } }` | `response.data.data.items` |

**If you're unsure: just paste the raw JSON response from Postman/curl into the prompt. The AI will figure it out.**

---

## Debugging When Things Don't Work

```
Problem: "No data shows"
  → Check: Are you getting 200? Look in browser DevTools / Flutter debug logs
  → Check: Did you parse the response correctly? Print the raw body
  → Fix: Match the actual JSON structure

Problem: "401 Unauthorized"
  → Check: Is the token being sent in the header?
  → Check: Has the token expired?
  → Fix: Re-login to get a fresh token

Problem: "CORS error" (browser only)
  → Fix: Backend needs to add CORS headers, or use a proxy
  → Workaround: Add "proxy": "http://localhost:3000" in package.json (React)

Problem: "Network Error"
  → Check: Is the backend server running?
  → Check: Is the URL correct (no typo)?
  → Check: Is there a firewall / VPN blocking?
  → Fix: Ping the server from terminal

Problem: "Loading forever"
  → Check: Did you set isLoading = false on both success AND error?
  → Fix: Always handle both paths
```

---

## Folder Structure Convention

Keep API code separated from UI code. This works for any stack:

```
your-project/
├── api/                        # All API calls
│   ├── client.js/ts/dart       # HTTP client setup (base URL, auth headers)
│   ├── products.js             # Product API functions
│   └── users.js                # User API functions
├── components/                 # UI components (React/Flutter)
│   ├── ProductList.jsx
│   └── ProductCard.jsx
├── hooks/                      # React hooks (or providers/ for Flutter)
│   └── useProducts.js
└── models/                     # Data models / types
    └── Product.ts
```

One file per feature (products.js, users.js) — not one file per endpoint.

---

## Your Workflow (30 seconds per feature)

```
1. Get API docs from backend team or Postman
2. Copy the prompt template from this guide
3. Fill in: stack, endpoint, request body, response JSON
4. Paste to AI
5. Copy the code files into your project
6. Done.
```

No backend knowledge required. The AI handles the HTTP, JSON parsing, error handling, and state management wiring.
