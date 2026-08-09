# API Documentation

Complete API reference for PRISMA Deep Research Agent.

## Base URL

- **Development**: `http://localhost:8000/api`
- **Production**: `https://your-domain.com/api`

## Health Check Endpoints

### GET `/health`

General health check.

**Response:**
```json
{
  "status": "healthy",
  "service": "PRISMA Deep Research Agent",
  "version": "1.0.0"
}
```

### GET `/health/live`

Kubernetes liveness probe (is service running?).

**Response:**
```json
{
  "status": "alive"
}
```

### GET `/health/ready`

Kubernetes readiness probe (is service ready for traffic?).

**Response:**
```json
{
  "status": "ready"
}
```

---

## Research Endpoints

### POST `/research/start`

Start a new research task.

**Headers:**
```
X-API-Keys: {"openai": "sk-...", "tavily": "tvly-...", "anthropic": "sk-ant-..."}
Content-Type: application/json
```

**Request Body:**
```json
{
  "topic": "Machine Learning in Healthcare",
  "discipline": "Computer Science",
  "depth": "comprehensive",
  "max_papers": 50,
  "api_keys": {
    "openai": "sk-...",
    "tavily": "tvly-...",
    "anthropic": "sk-ant-..."
  }
}
```

**Response (202 Accepted):**
```json
{
  "task_id": "research_Machine_Learning_in_Healthcare_12345",
  "status": "started",
  "message": "Research task initiated for 'Machine Learning in Healthcare' in Computer Science"
}
```

**Parameters:**
- `topic` (string, required): Research topic (1-500 characters)
- `discipline` (enum, required): One of:
  - `Computer Science`
  - `Biomedical`
  - `Physics`
  - `Chemistry`
  - `Engineering`
  - `Mathematics`
  - `Medicine`
  - `Other`
- `depth` (enum, optional): Search depth
  - `quick` - Fast search, limited results
  - `standard` - Balanced search (default)
  - `comprehensive` - Deep search, more results
  - `exhaustive` - Maximum search scope
- `max_papers` (integer, optional): 1-500, default 50
- `api_keys` (object, optional): User's BYOK API keys

### GET `/research/status/{task_id}`

Get status of a research task.

**Response:**
```json
{
  "task_id": "research_Machine_Learning_in_Healthcare_12345",
  "status": "searching",
  "progress": 0.45,
  "message": "Searching literature sources..."
}
```

**Status Values:**
- `started` - Task initialized
- `searching` - Searching literature sources
- `analyzing` - Analyzing results
- `generating` - Generating report
- `completed` - Task completed successfully
- `error` - Task failed

---

## File Endpoints

### GET `/files/download/{task_id}`

Download research results as ZIP file.

**Response:** Binary ZIP file

**Headers:**
```
Content-Type: application/zip
Content-Disposition: attachment; filename="research_results_<task_id>.zip"
```

### GET `/files/status/{task_id}`

Check if results are ready for download.

**Response:**
```json
{
  "task_id": "research_Machine_Learning_in_Healthcare_12345",
  "ready": true,
  "path": "/app/outputs/research_Machine_Learning_in_Healthcare_12345"
}
```

---

## WebSocket Endpoint

### WS `/ws/agent-logs`

Real-time agent status updates via WebSocket.

**Connection:**
```javascript
const ws = new WebSocket('ws://localhost:8000/ws/agent-logs');

ws.onmessage = (event) => {
  const data = JSON.parse(event.data);
  console.log(data);
  // Handle: data.task_id, data.status, data.message
};
```

**Message Format:**
```json
{
  "task_id": "research_...",
  "status": "searching",
  "message": "Found 45 papers from OpenAlex",
  "results": {
    "total_papers": 45,
    "sources": {
      "openalex": 45,
      "pubmed": 0,
      "arxiv": 0,
      "tavily": 0
    }
  }
}
```

---

## Error Responses

All errors return appropriate HTTP status codes with JSON body:

```json
{
  "detail": "Error description",
  "error_code": "INVALID_TOPIC",
  "timestamp": "2024-01-01T12:00:00Z"
}
```

**Common Errors:**

| Status | Code | Message |
|--------|------|---------|
| 400 | `INVALID_INPUT` | Topic and discipline required |
| 404 | `NOT_FOUND` | Research task not found |
| 500 | `INTERNAL_ERROR` | Server error |
| 503 | `SERVICE_UNAVAILABLE` | Literature API unreachable |

---

## Rate Limiting

- **Per IP**: 100 requests/minute
- **Per task**: 1 concurrent research task
- **WebSocket**: 1 connection/user

---

## Authentication

No authentication required for public endpoints. API keys (for OpenAI, Anthropic, etc.) are passed via headers and never stored on server.

```bash
curl -X POST http://localhost:8000/api/research/start \
  -H "Content-Type: application/json" \
  -H "X-API-Keys: {\"openai\": \"sk-...\"}" \
  -d '{
    "topic": "AI Ethics",
    "discipline": "Computer Science"
  }'
```

---

## Examples

### Python (requests library)

```python
import requests
import json

api_url = "http://localhost:8000/api"
api_keys = {
    "openai": "sk-...",
    "tavily": "tvly-..."
}

# Start research
response = requests.post(
    f"{api_url}/research/start",
    json={
        "topic": "Deep Learning",
        "discipline": "Computer Science",
        "max_papers": 50
    },
    headers={"X-API-Keys": json.dumps(api_keys)}
)

task_id = response.json()["task_id"]

# Check status
status = requests.get(f"{api_url}/research/status/{task_id}")
print(status.json())

# Download results
results = requests.get(f"{api_url}/files/download/{task_id}")
with open("results.zip", "wb") as f:
    f.write(results.content)
```

### JavaScript (fetch API)

```javascript
const apiUrl = "http://localhost:8000/api";
const apiKeys = {
  openai: "sk-...",
  tavily: "tvly-..."
};

// Start research
const response = await fetch(`${apiUrl}/research/start`, {
  method: "POST",
  headers: {
    "Content-Type": "application/json",
    "X-API-Keys": JSON.stringify(apiKeys)
  },
  body: JSON.stringify({
    topic: "Quantum Computing",
    discipline: "Physics",
    max_papers: 50
  })
});

const { task_id } = await response.json();

// Connect to WebSocket
const ws = new WebSocket(`ws://localhost:8000/ws/agent-logs`);
ws.onmessage = (event) => {
  console.log(JSON.parse(event.data));
};
```

### cURL

```bash
# Start research
curl -X POST http://localhost:8000/api/research/start \
  -H "Content-Type: application/json" \
  -H "X-API-Keys: {\"openai\": \"sk-...\"}" \
  -d '{
    "topic": "Biotechnology",
    "discipline": "Biomedical",
    "max_papers": 50
  }'

# Check health
curl http://localhost:8000/api/health

# Get status
curl http://localhost:8000/api/research/status/research_Biotechnology_12345
```

---

## API Versioning

Current API version: **1.0.0**

Future versions will be prefixed: `/api/v2/...`

Backward compatibility guaranteed within major versions.

---

## Changelog

### v1.0.0 (2024-01-01)

- Initial release
- Research endpoint
- WebSocket live logs
- File download support
- Multi-source literature search

---

For more details, see interactive API docs at `/docs` (Swagger UI) or `/redoc` (ReDoc).
