# LLM Provider Architecture & Switcher

This document outlines the LLM abstraction, provider client setups, and mock engine logic.

---

## 📐 Provider Class Structure

The copilot integrates with OpenAI, Google Gemini, and Azure OpenAI using a unified abstract class:

```mermaid
classDiagram
    class LLMProvider {
        +generate(prompt, system_instruction) str*
    }
    class OpenAIProvider {
        +api_key str
        +model str
        +generate(prompt, system_instruction) str
    }
    class GeminiProvider {
        +api_key str
        +model str
        +generate(prompt, system_instruction) str
    }
    class AzureOpenAIProvider {
        +api_key str
        +endpoint str
        +generate(prompt, system_instruction) str
    }

    LLMProvider <|-- OpenAIProvider
    LLMProvider <|-- GeminiProvider
    LLMProvider <|-- AzureOpenAIProvider
```

---

## 🪵 Heuristic Mock Fallback Engine

When environment variables (`OPENAI_API_KEY`, `GEMINI_API_KEY`) are missing, the system redirects queries to `MockLLMEngine.generate_mock_response(prompt)`.

This local mock engine intercepts keywords and returns deterministic data answers:
- **"Compare Kohli vs Rohit"**: Responds with a detailed comparative stats table.
- **"CSK Chepauk"**: Supplies historical pitch data (spin-friendly index) and home win rate.
- **"Death Bowler"**: Lists economy statistics for Bumrah and Pathirana.
- **General Queries**: Returns a generic cricket analyst response.
- **SQL Requests**: Returns a syntactically correct `SELECT` statement.
This guarantees that unit and API integration tests compile and run successfully in closed virtual env contexts.
