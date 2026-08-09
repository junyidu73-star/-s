# Contributing Guidelines

## How to Contribute

We welcome contributions! Please follow these guidelines:

### 1. Fork and Clone

```bash
git clone https://github.com/YOUR_USERNAME/prisma-research-agent.git
cd prisma-research-agent
```

### 2. Create Feature Branch

```bash
git checkout -b feature/amazing-feature
```

### 3. Make Changes

- Follow PEP 8 for Python code
- Follow ESLint rules for JavaScript/TypeScript
- Add tests for new features
- Update documentation

### 4. Commit and Push

```bash
git add .
git commit -m "Add amazing feature"
git push origin feature/amazing-feature
```

### 5. Create Pull Request

- Describe changes clearly
- Reference related issues
- Include test results

## Code Style

### Python

```bash
# Format code
black backend/ --line-length=100

# Lint
flake8 backend/

# Type checking
mypy backend/
```

### TypeScript/JavaScript

```bash
# Lint
npm run lint

# Format
npx prettier --write .
```

## Testing

```bash
# Run all tests
pytest backend/tests/ -v

# Run with coverage
pytest backend/tests/ --cov=backend
```

## Commit Message Format

```
<type>: <subject>

<body>

<footer>
```

Types: feat, fix, docs, style, refactor, test, chore

Example:
```
feat: Add Tavily search integration

Implement web search capability using Tavily API with BYOK support.
Includes request validation and error handling.

Closes #123
```

## Questions?

- Open an issue
- Start a discussion
- Check existing documentation

Thank you for contributing! 🚀
